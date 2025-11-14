## Phase 1: Foundation Knowledge (Learning)

### 1.1 Understanding Binary File Formats
- [ ] Learn what a file format is (why we need structure)
- [ ] Understand the concept of "headers" and "sections"
- [ ] Learn about endianness (little-endian vs big-endian)
- [ ] Understand memory alignment concepts

### 1.2 PE File Format Deep Dive
- [ ] Study DOS header structure (why it exists - backward compatibility)
- [ ] Understand PE signature and its purpose
- [ ] Learn COFF (Common Object File Format) header
- [ ] Study Optional Header (confusingly named - it's required!)
- [ ] Understand Section Headers and what each section contains
  - `.text` - executable code
  - `.data` - initialized data
  - `.rdata` - read-only data (strings, constants)
  - `.idata` - import table
  - `.reloc` - relocation table
  - `.rsrc` - resources (icons, etc.)

### 1.3 Memory Management Concepts
- [ ] Understand virtual memory vs physical memory
- [ ] Learn about memory pages and page alignment
- [ ] Study memory protection (read/write/execute permissions)
- [ ] Understand address spaces and base addresses
- [ ] Learn what RVA (Relative Virtual Address) means

### 1.4 Windows Process Architecture
- [ ] Understand what happens when you double-click an .exe
- [ ] Learn about the Windows loader (ntdll.dll's role)
- [ ] Study Process Environment Block (PEB)
- [ ] Study Thread Environment Block (TEB)
- [ ] Understand the difference between user mode and kernel mode

## Phase 2: Implementation Stages

### Stage 1: PE Parser (Read-Only Analysis)
Goal: Read and display information about the PE file

#### Tasks:
- [ ] Task 1.1: Open and read the PE file from disk
- [ ] Task 1.2: Parse DOS header
  - [ ] Verify MZ signature (0x5A4D)
  - [ ] Extract `e_lfanew` (offset to PE header)
- [ ] Task 1.3: Parse PE signature
  - [ ] Seek to `e_lfanew` offset
  - [ ] Verify PE signature (0x00004550 - "PE\0\0")
- [ ] Task 1.4: Parse COFF File Header
  - [ ] Extract machine type (x86/x64)
  - [ ] Get number of sections
  - [ ] Get timestamp
- [ ] Task 1.5: Parse Optional Header
  - [ ] Extract magic number (PE32 vs PE32+)
  - [ ] Get AddressOfEntryPoint (where main() is)
  - [ ] Get ImageBase (preferred load address)
  - [ ] Get SizeOfImage (total memory needed)
  - [ ] Parse Data Directory entries
- [ ] Task 1.6: Parse Section Headers
  - [ ] Read all section headers
  - [ ] Display section names, sizes, addresses
  - [ ] Show section characteristics (readable/writable/executable)

Milestone 1: You can run your program and it prints all PE information

### Stage 2: Memory Allocator
Goal: Allocate memory and load PE sections into it

#### Tasks:
- [ ] Task 2.1: Allocate memory for the entire image
  - [ ] Try to allocate at ImageBase (preferred address)
  - [ ] If that fails, allocate anywhere
  - [ ] Allocate `SizeOfImage` bytes
- [ ] Task 2.2: Copy PE headers to memory
  - [ ] Copy DOS header, PE headers to base address
  - [ ] This preserves the structure for later use
- [ ] Task 2.3: Load each section into memory
  - [ ] For each section header:
    - [ ] Calculate destination address (base + VirtualAddress)
    - [ ] Seek to PointerToRawData in file
    - [ ] Read SizeOfRawData bytes
    - [ ] Copy to memory at VirtualAddress
- [ ] Task 2.4: Set proper memory permissions
  - [ ] .text → Read + Execute
  - [ ] .data → Read + Write
  - [ ] .rdata → Read only
- [ ] Task 2.5: Zero-fill uninitialized sections
  - [ ] If VirtualSize > SizeOfRawData, zero the remaining bytes

Milestone 2: PE file is fully loaded in memory at the correct addresses

### Stage 3: Import Resolution (DLL Loading)
Goal: Link your program to external functions (printf, ExitProcess, etc.)

#### Prerequisites:
- [ ] Understand what DLLs are
- [ ] Learn about dynamic linking
- [ ] Study Import Address Table (IAT)
- [ ] Understand Import Lookup Table (ILT)

#### Tasks:
- [ ] Task 3.1: Find Import Directory
  - [ ] Read DataDirectory[IMAGE_DIRECTORY_ENTRY_IMPORT]
  - [ ] Get RVA and size of import table
- [ ] Task 3.2: Parse Import Descriptors
  - [ ] For each imported DLL:
    - [ ] Get DLL name from the Name RVA
    - [ ] Display which DLLs are needed (msvcrt.dll, kernel32.dll, etc.)
- [ ] Task 3.3: Load required DLLs
  - [ ] For each DLL:
    - [ ] Call LoadLibrary (on Windows) or dlopen (on Linux)
    - [ ] This recursively loads the DLL using the system loader
- [ ] Task 3.4: Resolve function addresses
  - [ ] Walk the Import Lookup Table (ILT)
  - [ ] For each import:
    - [ ] Check if import by name or ordinal
    - [ ] Call GetProcAddress to get function address
    - [ ] Write address to Import Address Table (IAT)
- [ ] Task 3.5: Handle forwarded imports
  - [ ] Some imports forward to other DLLs
  - [ ] Parse forwarder strings and resolve correctly

Milestone 3: All imported functions are resolved; IAT contains real addresses

### Stage 4: Relocation Processing
Goal: Fix hardcoded addresses if PE doesn't load at ImageBase

#### Prerequisites:
- [ ] Understand why relocations are needed
- [ ] Learn about absolute vs relative addressing
- [ ] Study relocation types (ABSOLUTE, HIGHLOW, DIR64)

#### Tasks:
- [ ] Task 4.1: Check if relocation is needed
  - [ ] Compare actual load address to ImageBase
  - [ ] If same, skip this entire stage
  - [ ] Calculate delta = actual_address - ImageBase
- [ ] Task 4.2: Find Relocation Directory
  - [ ] Read DataDirectory[IMAGE_DIRECTORY_ENTRY_BASERELOC]
  - [ ] Get RVA and size of relocation table
- [ ] Task 4.3: Parse relocation blocks
  - [ ] Each block has:
    - [ ] VirtualAddress (page RVA)
    - [ ] SizeOfBlock
    - [ ] Array of relocation entries
- [ ] Task 4.4: Apply relocations
  - [ ] For each relocation entry:
    - [ ] Extract type (high 4 bits)
    - [ ] Extract offset (low 12 bits)
    - [ ] Calculate address to patch
    - [ ] Read current value
    - [ ] Add delta to value
    - [ ] Write back corrected value
- [ ] Task 4.5: Handle different relocation types
  - [ ] IMAGE_REL_BASED_ABSOLUTE (skip)
  - [ ] IMAGE_REL_BASED_HIGHLOW (32-bit)
  - [ ] IMAGE_REL_BASED_DIR64 (64-bit)

Milestone 4: All hardcoded addresses are fixed; PE works at any load address

### Stage 5: TLS Callbacks (Optional but Important)
Goal: Execute Thread Local Storage initialization callbacks

#### Tasks:
- [ ] Task 5.1: Find TLS Directory
  - [ ] Read DataDirectory[IMAGE_DIRECTORY_ENTRY_TLS]
- [ ] Task 5.2: Parse TLS callbacks array
  - [ ] Get AddressOfCallBacks
  - [ ] It's a null-terminated array of function pointers
- [ ] Task 5.3: Execute TLS callbacks
  - [ ] Call each callback before entry point
  - [ ] Pass DLL_PROCESS_ATTACH reason

Milestone 5: TLS initialized (many programs skip this, so optional for Hello World)

### Stage 6: Exception Handling Setup (Optional)
Goal: Set up Structured Exception Handling (SEH)

#### Tasks:
- [ ] Task 6.1: Find Exception Directory
  - [ ] Read DataDirectory[IMAGE_DIRECTORY_ENTRY_EXCEPTION]
- [ ] Task 6.2: Register exception handlers
  - [ ] On Windows: RtlAddFunctionTable
  - [ ] On Linux: You'll need to emulate this

Milestone 6: Exceptions can be caught (optional for basic loader)

### Stage 7: Execution
Goal: Jump to entry point and run the program!

#### Tasks:
- [ ] Task 7.1: Set up execution environment
  - [ ] Initialize stack
  - [ ] Set up command-line arguments
  - [ ] Prepare environment variables
  - [ ] Initialize stdin/stdout/stderr
- [ ] Task 7.2: Calculate entry point address
  - [ ] entry_point = ImageBase + AddressOfEntryPoint
- [ ] Task 7.3: Cast to function pointer
  - [ ] Create function pointer with correct signature
  - [ ] For EXE: `int (*entry)(void)`
  - [ ] For DLL: `BOOL (*DllMain)(HINSTANCE, DWORD, LPVOID)`
- [ ] Task 7.4: Execute!
  - [ ] Call the entry point
  - [ ] Watch "Hello, World!\n" appear!
  - [ ] Handle the return value

