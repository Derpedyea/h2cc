# h2cc

> **Archived.** Use [FTLC](https://github.com/rysana-os/ftlc) 0.5.8 or later instead. Its experimental `-fdlopen` flag loads C libraries such as SDL3 and Vulkan at run time, so Hydrogen no longer needs `--native-object` or this fork. h2cc stays at FTLC 0.5.3 and gets no more updates.

An experimental [FTLC](https://github.com/rysana-os/ftlc) fork for Hydrogen. On Linux x86-64, `--native-object` compiles a whole C or C++ program into one ELF object that the system linker can link with SDL3, Vulkan and other C libraries. The default build stays static.

## Build

Install [FTLC 0.4.24](https://github.com/rysana-os/ftlc/releases/tag/0.4.24) on PATH, then run `./build.sh`. The compiler is `build/h2cc`.

```sh
build/h2cc --native-object -O3 main.cpp -o main.o
cc -no-pie -pthread main.o -lSDL3 -lvulkan -o app
```

After running the tests, add `-isystem build/include` for SDL3 and Vulkan headers. Pass all source files together. Use fixed C signatures with scalars up to 64 bits and data pointers. Pass structs by pointer. Regular FTLC function pointers are IDs. See [callback.cpp](tests/callback.cpp) for a named export and a synchronous Vulkan callback.

## Tests

Run `./tests/check.sh` with a C compiler, SDL3 and Vulkan development headers, glslc, a Vulkan 1.3 driver and a display. CI uses Mesa and Xvfb.

## License

MIT, with a runtime exception: programs you compile with FTLC are yours. A few math routines are from LLVM and
Arm, under Apache 2.0 with LLVM exceptions ([LICENSE](LICENSE)).

FTLC and its logo are trademarks of Rysana, Inc.; please give a modified version a different name.
