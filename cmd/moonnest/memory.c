#include <stdint.h>

#if defined(_WIN32)
#include <windows.h>
#include <psapi.h>

typedef BOOL(WINAPI *moonnest_get_process_memory_info_fn)(
    HANDLE, PPROCESS_MEMORY_COUNTERS, DWORD);

uint64_t moonnest_peak_working_set(void) {
  HMODULE module = LoadLibraryA("psapi.dll");
  if (module == NULL) {
    return 0;
  }
  moonnest_get_process_memory_info_fn get_memory_info =
      (moonnest_get_process_memory_info_fn)GetProcAddress(
          module, "GetProcessMemoryInfo");
  if (get_memory_info == NULL) {
    FreeLibrary(module);
    return 0;
  }
  PROCESS_MEMORY_COUNTERS counters;
  ZeroMemory(&counters, sizeof(counters));
  counters.cb = sizeof(counters);
  BOOL ok = get_memory_info(GetCurrentProcess(), &counters, sizeof(counters));
  FreeLibrary(module);
  return ok ? (uint64_t)counters.PeakWorkingSetSize : 0;
}

#else
#include <sys/resource.h>

uint64_t moonnest_peak_working_set(void) {
  struct rusage usage;
  if (getrusage(RUSAGE_SELF, &usage) != 0) {
    return 0;
  }
#if defined(__APPLE__)
  return (uint64_t)usage.ru_maxrss;
#else
  return (uint64_t)usage.ru_maxrss * 1024ULL;
#endif
}
#endif
