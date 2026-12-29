
#!/bin/bash
set -euo pipefail

# Check input
if [ $# -ne 1 ]; then
    echo "Usage: ./build.sh program.cpp"
    exit 1
fi

SOURCE="$1"

if [ ! -f "$SOURCE" ]; then
    echo "Error: C++ file not found: $SOURCE"
    exit 1
fi

echo "=================================="
echo "     RISC-V C++ BUILD SYSTEM"
echo "=================================="

# Toolchain
CXX=riscv64-unknown-elf-g++
OBJCOPY=riscv64-unknown-elf-objcopy
OBJDUMP=riscv64-unknown-elf-objdump

# Output names
BASE="${SOURCE%.*}"

echo "[1/4] Compiling C++ to RISC-V ELF..."

$CXX \
    -march=rv32i \
    -mabi=ilp32 \
    -O1 \
    -ffreestanding \
    -fno-exceptions \
    -fno-rtti \
    -fno-pic \
    -nostdlib \
    -nostartfiles \
    -Wl,-T,link.ld \
    -Wl,--no-relax \
    -Wl,--build-id=none \
    -Wl,-Map="${BASE}.map" \
    "$SOURCE" \
    -o "${BASE}.elf"

echo "[2/4] Extracting instruction memory..."

$OBJCOPY \
    -O binary \
    -j .text \
    "${BASE}.elf" \
    instruction.bin

echo "[3/4] Extracting data memory..."

$OBJCOPY \
    -O binary \
    -j .data \
    "${BASE}.elf" \
    data.bin

echo "[4/4] Generating MEM files..."

# Convert instruction binary into byte-per-line HEX
od -An -v -t x1 instruction.bin |
awk '{for(i=1;i<=NF;i++) print toupper($i)}' \
> instruction.mem

# Create 1024-byte data memory, initially zero,
# then copy initialized data into it.
python3 - <<'PY'
data = open("data.bin", "rb").read()

if len(data) > 1024:
    raise SystemExit("Error: Data memory exceeds 1024 bytes.")

memory = bytearray(1024)
memory[:len(data)] = data

with open("data.mem", "w") as f:
    for byte in memory:
        f.write(f"{byte:02X}\n")
PY

echo ""
echo "=================================="
echo "BUILD SUCCESSFUL!"
echo "=================================="
echo "Generated files:"
echo "  instruction.mem"
echo "  data.mem"
echo "  ${BASE}.elf"
echo "  ${BASE}.map"
echo ""
echo "Instruction bytes: $(wc -l < instruction.mem)"
echo "Data memory bytes: $(wc -l < data.mem)"
echo "=================================="
