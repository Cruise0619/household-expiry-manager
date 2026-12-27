# 家庭医药箱：家庭药品保质期管理

面向 2026“仓颉杯”智能编程大赛的仓颉 HarmonyOS 应用。项目聚焦家庭药品有效期管理，通过药盒拍照识别减少手工录入成本，并集中展示临期与过期药品。

## 技术结构

- HarmonyOS 6.0.2(22)
- Cangjie 1.1.0
- ArkUI 声明式界面
- MVVM：View、ViewModel、Repository、Service 分层
- Cangjie `entry` 与 ArkTS `avatar_picker` 两个 HAP；后者承载头像选择、拍照与 OCR 桥接

## 已实现

- 药品总数与临期概览
- 按到期时间排列的家庭药品清单，支持搜索、分类/状态筛选、编辑和移除
- 药盒识别解析与结果确认流程（设备端拍照入口仍有阻塞，见验证状态）
- 药品名称、分类、规格与有效期校验
- 日期支持文本输入与折叠选择器，分类使用滚动选择器，数量支持自由输入
- 概览、清单、录入、设置四标签导航
- 设置页提供个人资料、刷新数据、隐私与权限、免责声明和关于应用
- 纯仓颉临期状态计算服务
- 基于 ArkData 关系型数据库（SQLite）的本地药品数据持久化
- 个人资料通过用户首选项保存在本机

## 运行

1. 使用安装了 Cangjie Plugin 的 DevEco Studio 6.1+ 打开本目录。
2. 确认 SDK 为 HarmonyOS 6.0.2(22)，仓颉编译器为 1.1.0。
3. 选择 `entry` 模块和 phone 模拟器（x86_64）或真机（arm64-v8a）。
4. 模拟器可直接运行 Debug；真机安装需先在 Project Structure > Signing Configs 配置签名。

> 如果模拟器使用热启动快照时报 `EMULATOR_SNAPSHOT_BOOT_FAILED`，模拟器会在部署过程中重启，DevEco 可能报 `00401017`/文件传输失败。请先在 Device Manager 中冷启动模拟器，等系统完全进入桌面后再点击 Run。

项目附带两套 ABI 的 `stdx`，可直接满足模拟器和真机构建。

## 验证状态（2026-12-27）

- 77 项领域/仓储纯逻辑测试、24 项 OCR 文本解析测试通过；这些测试不等于真实图片识别验证。
- `assembleApp` 构建通过；API 26 模拟器上两个模块均可覆盖安装，已有 5 条药品数据保留。
- 修复真实日期计算、日期与数量校验、数据库失败提示，以及识别结果混入上一份药品草稿的问题。
- 拍照入口在当前模拟器仍停留于功能模块启动页；真实相机、相册识别及头像选择尚未通过端到端验收。当前版本不能作为正式发布版本。
- 原生页面已截图检查；外部 vision 脚本因未配置 API key 未完成分析。
- 真机发布仍需配置签名，并验证拍照/取消/超时、头像保存/放弃、重启后数据持久化。

安装时须同时包含两个模块（覆盖安装，勿卸载以免丢失本地数据）：

```powershell
hdc install -r entry/build/default/outputs/default/entry-default-unsigned.hap avatar_picker/build/default/outputs/default/avatar_picker-default-unsigned.hap
```

逻辑回归测试：`tests/domain/run.ps1`、`tests/ocr/run.ps1`。

## MVVM 数据流

`EntryView -> HomeViewModel -> IItemRepository / ExpirationService -> HouseholdItem`

界面只负责展示和转发操作；ViewModel 管理页面状态与校验；Repository 提供数据；Service 封装保质期业务规则。

## 本地数据持久化

- 应用启动时在 `MainAbility.onWindowStageCreate` 中创建 `RdbItemRepository`，页面加载前完成数据库初始化。
- 药品数据保存在应用沙箱内的 SQLite 数据库 `expiry_keeper.db` 中，核心表为 `household_items`。
- 个人资料（昵称、头像、性别）保存在本机用户首选项中，与药品数据库分开管理。
- 新增、修改和移除药品时立即执行 SQL 写入，应用被强制停止或重启后数据仍然保留；卸载应用会清除数据库和个人资料。
- 全程不需要联网，不需要连接电脑上的 MySQL 或 MongoDB，也不需要新增网络权限。

## 生产日期与有效期

- OCR 按同一行的明确标签分别提取生产日期（生产日期/生产时间/制造日期/MFG/MFD）和有效期至（有效期至/失效日期/到期日期/过期日期/EXP）。支持年优先的中文、横杠、点、斜杠及八位数字日期。
- 生产日期为选填字段，支持核对、编辑和本地保存；升级时为旧记录增加空字段，不删除原数据。
- 无标签日期、批号、月份不完整、无效日期或冲突不自动填写；不通过保质期推算到期日。生产日期不得晚于有效期至。
- 本次逻辑测试与构建通过，真实拍照识别仍受上述模块启动阻塞影响；新字段重启持久化尚待设备完整回归。
