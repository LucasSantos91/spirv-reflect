const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const spirv_reflect_dep = b.dependency("spirv_reflect", .{
        .target = target,
        .optimize = optimize,
    });
    const spirv_reflect_module = spirv_reflect_dep.module("spirv-reflect");
    const install_translated = b.addInstallFile(spirv_reflect_module.root_source_file.?, "translated_spirv_reflect.zig");
    b.getInstallStep().dependOn(&install_translated.step);

    const compile_shaders = b.addSystemCommand(&.{
        "slangc",     "-target", "spirv", "-profile",      "glsl_330",
        "-Wno-50011", "-O0",     "-g3",   "-fspv-reflect", "-o",
    });

    const shaders = compile_shaders.addOutputFileArg("shaders.spv");

    compile_shaders.addFileArg(b.path("src/shaders.slang"));

    const install_shader = b.addInstallBinFile(shaders, "shaders.spv");
    b.getInstallStep().dependOn(&install_shader.step);

    const shaders_module = b.createModule(.{
        .root_source_file = shaders,
    });

    const exe = b.addExecutable(.{
        .name = "example",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .module = spirv_reflect_module, .name = "spirv-reflect" },
                .{ .module = shaders_module, .name = "shaders" },
            },
        }),
    });
    b.installArtifact(exe);
    const run_step = b.step("run", "run the program");
    run_step.dependOn(b.getInstallStep());
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);
}
