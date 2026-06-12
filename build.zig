const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const upstream = b.dependency("spirv-reflect", .{});
    const translate = b.addTranslateC(.{
        .root_source_file = upstream.path("spirv_reflect.h"),
        .target = target,
        .optimize = optimize,
    });
    const module = b.addModule("spirv-reflect", .{
        .root_source_file = translate.getOutput(),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    module.addCSourceFile(.{
        .file = upstream.path("spirv_reflect.c"),
        .flags = if (optimize == .Debug) &.{} else &.{"NDEBUG"},
    });
}
