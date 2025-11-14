// most minimalist version of hello world.
__declspec(dllimport) void *__stdcall GetStdHandle(unsigned int nStdHandle);
__declspec(dllimport) int __stdcall WriteFile(void *hFile, const void *lpBuffer, unsigned int nNumberOfBytesToWrite, unsigned int *lpNumberOfBytesWritten, void *lpOverlapped);
__declspec(dllimport) void __stdcall ExitProcess(unsigned int uExitCode);

void mainCRTStartup()
{
    const char msg[] = "hello world...";
    void *handle = GetStdHandle((unsigned int)-11);
    unsigned int written;

    WriteFile(handle, msg, 14, &written, 0);
    ExitProcess(0);
}
