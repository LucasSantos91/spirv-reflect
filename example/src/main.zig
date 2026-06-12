const std = @import("std");
const spr = @import("spirv-reflect");

pub fn main() void {
    const shaders = @embedFile("shaders");
    var module: spr.SpvReflectShaderModule = undefined;
    std.debug.assert(spr.spvReflectCreateShaderModule(shaders.len, shaders.ptr, &module) == spr.SPV_REFLECT_RESULT_SUCCESS);
    for (module.input_variables[0..module.input_variable_count]) |v| {
        std.debug.print("\n{}\n", .{v.*});
    }
}
