#include "client/session_memory.h"

#include <windows.h>

#include <algorithm>
#include <format>

namespace rc::client {

namespace {
std::wstring Section(const std::wstring& key) {
  std::wstring s = L"remember-";
  for (wchar_t c : key) s += (c == L']' || c == L'[' || c == L'=' || c < 32) ? L'_' : c;
  return s;
}
}  // namespace

std::wstring FormatVirtuals(const std::vector<VirtualScreenSize>& v) {
  std::wstring s;
  for (const auto& x : v) s += std::format(L"{}{}x{}@{}", s.empty() ? L"" : L";", x.w, x.h, x.hz);
  return s;
}

std::vector<VirtualScreenSize> ParseVirtuals(const std::wstring& s) {
  std::vector<VirtualScreenSize> v;
  size_t i = 0;
  while (i < s.size() && v.size() < 8) {
    size_t j = s.find(L';', i);
    if (j == std::wstring::npos) j = s.size();
    VirtualScreenSize x;
    if (swscanf_s(s.substr(i, j - i).c_str(), L"%dx%d@%d", &x.w, &x.h, &x.hz) == 3 && x.w >= 640 && x.w <= 7680 &&
        x.h >= 480 && x.h <= 4320 && x.hz >= 24 && x.hz <= 500)
      v.push_back(x);
    i = j + 1;
  }
  return v;
}

HostMemory LoadHostMemory(const std::wstring& path, const std::wstring& key) {
  HostMemory m;
  if (key.empty()) return m;
  const std::wstring sec = Section(key);
  wchar_t buf[512] = {};
  GetPrivateProfileStringW(sec.c_str(), L"virtual", L"", buf, 512, path.c_str());
  m.virtuals = ParseVirtuals(buf);
  m.closed = static_cast<uint32_t>(GetPrivateProfileIntW(sec.c_str(), L"closed", 0, path.c_str())) & 0xFEu;
  m.privacy = GetPrivateProfileIntW(sec.c_str(), L"privacy", 0, path.c_str()) != 0;
  return m;
}

void SaveHostMemory(const std::wstring& path, const std::wstring& key, const HostMemory& m) {
  if (key.empty()) return;
  const std::wstring sec = Section(key);
  WritePrivateProfileStringW(sec.c_str(), L"virtual", FormatVirtuals(m.virtuals).c_str(), path.c_str());
  WritePrivateProfileStringW(sec.c_str(), L"closed", std::to_wstring(m.closed & 0xFEu).c_str(), path.c_str());
  WritePrivateProfileStringW(sec.c_str(), L"privacy", m.privacy ? L"1" : L"0", path.c_str());
}

}  // namespace rc::client
