// Build-time helper: assemble patched DXIL and validate/sign it using Microsoft's DXC.
#include <windows.h>
#include <dxcapi.h>
#include <wrl/client.h>
#include <fstream>
#include <iostream>
#include <filesystem>
#include <stdexcept>
#include <string>
using Microsoft::WRL::ComPtr;
void check(HRESULT hr, const char* what) {
    if (FAILED(hr)) { std::cerr << what << ": 0x" << std::hex << static_cast<unsigned>(hr) << '\n'; throw std::runtime_error(what); }
}
ComPtr<IDxcBlob> result(IDxcOperationResult* op, const char* what) {
    HRESULT status = E_FAIL;
    check(op->GetStatus(&status), "GetStatus");
    if (FAILED(status)) {
        ComPtr<IDxcBlobEncoding> errors;
        if (SUCCEEDED(op->GetErrorBuffer(&errors)) && errors)
            std::cerr.write(static_cast<const char*>(errors->GetBufferPointer()), static_cast<std::streamsize>(errors->GetBufferSize()));
        check(status, what);
    }
    ComPtr<IDxcBlob> blob;
    check(op->GetResult(&blob), what);
    if (!blob || !blob->GetBufferSize()) throw std::runtime_error("empty DXIL result");
    return blob;
}
int wmain(int argc, wchar_t** argv) {
    if (argc != 5) { std::cerr << "assemble-native dxcompiler.dll input.ll original.cso output.inc\n"; return 2; }
    try {
        HMODULE module = LoadLibraryExW(argv[1], nullptr, LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_DEFAULT_DIRS);
        if (!module) throw std::runtime_error("cannot load dxcompiler.dll");
        auto create = reinterpret_cast<DxcCreateInstanceProc>(GetProcAddress(module, "DxcCreateInstance"));
        if (!create) throw std::runtime_error("missing DxcCreateInstance");
        ComPtr<IDxcUtils> utils;
        ComPtr<IDxcAssembler> assembler;
        ComPtr<IDxcValidator> validator;
        check(create(CLSID_DxcUtils, IID_PPV_ARGS(&utils)), "create utils");
        check(create(CLSID_DxcAssembler, IID_PPV_ARGS(&assembler)), "create assembler");
        check(create(CLSID_DxcValidator, IID_PPV_ARGS(&validator)), "create validator");
        ComPtr<IDxcBlobEncoding> ir, original;
        UINT32 cp = DXC_CP_UTF8;
        check(utils->LoadFile(argv[2], &cp, &ir), "read IR");
        check(utils->LoadFile(argv[3], nullptr, &original), "read original");
        ComPtr<IDxcOperationResult> assembled;
        check(assembler->AssembleToContainer(ir.Get(), &assembled), "assemble");
        auto blob = result(assembled.Get(), "assemble DXIL");
        // Preserve the original embedded root signature if the assembler omitted it.
        ComPtr<IDxcContainerReflection> original_ref, patched_ref;
        check(create(CLSID_DxcContainerReflection, IID_PPV_ARGS(&original_ref)), "create reflection");
        check(create(CLSID_DxcContainerReflection, IID_PPV_ARGS(&patched_ref)), "create reflection");
        check(original_ref->Load(original.Get()), "reflect original");
        check(patched_ref->Load(blob.Get()), "reflect patched");
        constexpr UINT32 root_part = 0x30535452; // RTS0
        UINT32 root_index = 0, patched_index = 0;
        check(original_ref->FindFirstPartKind(root_part, &root_index), "original root signature");
        ComPtr<IDxcBlob> root;
        check(original_ref->GetPartContent(root_index, &root), "read root signature");
        if (FAILED(patched_ref->FindFirstPartKind(root_part, &patched_index))) {
            ComPtr<IDxcContainerBuilder> builder;
            check(create(CLSID_DxcContainerBuilder, IID_PPV_ARGS(&builder)), "create builder");
            check(builder->Load(blob.Get()), "load assembled container");
            check(builder->AddPart(root_part, root.Get()), "restore root signature");
            ComPtr<IDxcOperationResult> built;
            check(builder->SerializeContainer(&built), "serialize container");
            blob = result(built.Get(), "restore root signature");
        }
        ComPtr<IDxcOperationResult> validated;
        check(validator->Validate(blob.Get(), DxcValidatorFlags_InPlaceEdit, &validated), "validate");
        blob = result(validated.Get(), "validate DXIL");
        std::ofstream out(std::filesystem::path(argv[4]), std::ios::binary);
        if (!out) throw std::runtime_error("cannot write include");
        const auto stem = std::filesystem::path(argv[2]).stem().string();
        out << "static constexpr unsigned char kNativeNoSharp_" << stem << "[] = {\n";
        auto* bytes = static_cast<const unsigned char*>(blob->GetBufferPointer());
        for (size_t i = 0; i < blob->GetBufferSize(); ++i) {
            out << static_cast<unsigned>(bytes[i]) << ',';
            if ((i & 15u) == 15u) out << '\n';
        }
        out << "\n};\n";
        if (!out) throw std::runtime_error("write failed");
        std::cout << "Validated no-sharpening shader " << stem << '\n';
        return 0;
    } catch (const std::exception& e) { std::cerr << e.what() << '\n'; return 1; }
}
