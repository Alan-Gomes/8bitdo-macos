@ Rumble write handler (file offset 0x123C4, fw 0x183A8).
@ r0 = write buffer: [10]=LT [11]=RT [12]=LOW [13]=HIGH motor bytes.
@ Each motor = max(handle, trigger); if nonzero -> min(255, 3*v + 60).
@ Build: tc32-elf-as -o h.o rumble_handler.s
@        tc32-elf-ld -Ttext=0x123c4 --defsym=motor=0x9b30 -o h.elf h.o
@        tc32-elf-objcopy -O binary --only-section=.text h.elf h.bin
    .text
handler:
    tpush {r4, lr}
    tadd r4, r0, #0
    tloadrb r0, [r4, #12]
    tloadrb r2, [r4, #10]
    tcmp r0, r2
    tjcs 1f
    tmov r0, r2
1:
    tcmp r0, #0
    tjeq 2f
    tshftl r2, r0, #1
    tadd r0, r2
    tadd r0, #60
    tcmp r0, #255
    tjls 2f
    tmovs r0, #255
2:
    tloadrb r1, [r4, #13]
    tloadrb r3, [r4, #11]
    tcmp r1, r3
    tjcs 3f
    tmov r1, r3
3:
    tcmp r1, #0
    tjeq 4f
    tshftl r3, r1, #1
    tadd r1, r3
    tadd r1, #60
    tcmp r1, #255
    tjls 4f
    tmovs r1, #255
4:
    tmovs r2, #30
    tjl motor
    tmovs r0, #0
    tpop {r4, pc}
