package devtools

import "core:fmt"
import "core:mem"
import "core:os"
import "game:data"

main :: proc() {
	_pack()
}

// pack loadable rules into a binary blob
_pack :: proc() {
	data.init_datamodel_memory()
	data.deserialize_rules_layer_from_disk()

	rules_handle, _ := os.open("content/rules.bin", {.Write, .Create, .Trunc}, os.Permissions_Default_File)
	vaults_handle, _ := os.open("content/vault.bin", {.Write, .Create, .Trunc}, os.Permissions_Default_File)
	defer os.close(rules_handle)
	defer os.close(vaults_handle)

	write_section :: proc(desc: string, f: ^os.File, data: []$T) -> (bytes_written: int, ok: bool) {
		count := u64(len(data))
		os.write_ptr(f, &count, size_of(count))
		blob := mem.slice_to_bytes(data)
		os.write(f, blob)
		fmt.println("packed", desc, "(", count, "items ) ->", len(blob), "bytes ; into", os.name(f))
		return len(blob) + size_of(count), true
	}
	write_section("unit rules", rules_handle, data.rules.units[:])
	write_section("string vault", vaults_handle, data.vaults.strings[:])
}

unpack_rules :: proc() {
	data.init_datamodel_memory()
	rules_handle, _ := os.open("content/rules.bin", {.Read}, os.Permissions_Default_File)
	vaults_handle, _ := os.open("content/vault.bin", {.Read}, os.Permissions_Default_File)
	defer os.close(rules_handle)
	defer os.close(vaults_handle)

	fill_array :: proc(f: ^os.File, arr: ^[dynamic]$T) {
		count: u64; os.read_ptr(f, &count, size_of(count)) // read count
		resize(arr, int(count)) // already uses the same allocator
		os.read(f, mem.slice_to_bytes(arr[:])) // stores data in data
	}

	fill_array(rules_handle, &data.rules.units)
	fill_array(vaults_handle, &data.vaults.strings)
}
