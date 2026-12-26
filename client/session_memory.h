// 控制端记住上次的选择，下次连上同一台电脑时照原样恢复（用户 12-21 要的）。
// 按对方电脑记（设备码，用地址连的就是地址）：「+」加的虚拟屏（几块、多大）、关掉的实体屏、隐私屏。
// 存在 settings.ini 的 [remember-<设备码>] 段。游戏模式、参数面板、全屏是看画面的习惯，不分电脑，存在 [view]
#pragma once
#include <cstdint>
#include <string>
#include <vector>

namespace rc::client {

struct VirtualScreenSize {
  int w = 1920, h = 1080, hz = 60;
  bool operator==(const VirtualScreenSize&) const = default;
};

struct HostMemory {
  std::vector<VirtualScreenSize> virtuals;  // 断开时开着的虚拟屏
  uint32_t closed = 0;                       // 关掉的实体屏（位掩码，第 1 块屏不算）
  bool privacy = false;
};

// 「1920x1080@60;2560x1440@144」。认不出的段跳过，最多 8 块
std::wstring FormatVirtuals(const std::vector<VirtualScreenSize>& v);
std::vector<VirtualScreenSize> ParseVirtuals(const std::wstring& s);

// key 为空时不读不写。path = settings.ini
// 对方是不是旧到不认识隐私屏（内部版本 46 起有）。build = -1 表示还不知道：不当成旧版本
inline bool PrivacyTooOld(int build) { return build >= 0 && build < 46; }

HostMemory LoadHostMemory(const std::wstring& path, const std::wstring& key);
void SaveHostMemory(const std::wstring& path, const std::wstring& key, const HostMemory& m);

}  // namespace rc::client
