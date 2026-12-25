# 家庭医药箱：家庭药品保质期管理

面向 2026“仓颉杯”智能编程大赛的仓颉 HarmonyOS 应用。项目聚焦家庭药品有效期管理，通过药盒拍照识别减少手工录入成本，并集中展示临期与过期药品。

## 技术结构

- HarmonyOS 6.0.2(22)
- Cangjie 1.1.0
- ArkUI 声明式界面
- MVVM：View、ViewModel、Repository、Service 分层
- 单 entry HAP，离线运行，无网络权限和第三方运行时依赖

## 已实现

- 药品总数与临期概览
- 按到期时间排列的家庭药品清单
- 药盒拍照识别与结果确认流程
- 药品名称、分类、规格与有效期校验
- 概览、清单、添加三标签导航
- 纯仓颉临期状态计算服务
- 基于 ArkData 关系型数据库（SQLite）的本地数据持久化
- 首次安装自动写入演示数据，后续增删数据在重启应用后保留

## 运行

1. 使用安装了 Cangjie Plugin 的 DevEco Studio 6.1+ 打开本目录。
2. 确认 SDK 为 HarmonyOS 6.0.2(22)，仓颉编译器为 1.1.0。
3. 选择 `entry` 模块和 phone 模拟器（x86_64）或真机（arm64-v8a）。
4. 模拟器可直接运行 Debug；真机安装需先在 Project Structure > Signing Configs 配置签名。

> 如果模拟器使用热启动快照时报 `EMULATOR_SNAPSHOT_BOOT_FAILED`，模拟器会在部署过程中重启，DevEco 可能报 `00401017`/文件传输失败。请先在 Device Manager 中冷启动模拟器，等系统完全进入桌面后再点击 Run。

项目附带两套 ABI 的 `stdx`，可直接满足模拟器和真机构建。

## MVVM 数据流

`EntryView -> HomeViewModel -> IItemRepository / ExpirationService -> HouseholdItem`

界面只负责展示和转发操作；ViewModel 管理页面状态与校验；Repository 提供数据；Service 封装保质期业务规则。

## 本地数据持久化

- 应用启动时在 `MainAbility.onWindowStageCreate` 中创建 `RdbItemRepository`，页面加载前完成数据库初始化。
- 数据保存在应用沙箱内的 SQLite 数据库 `expiry_keeper.db` 中，核心表为 `household_items`。
- 首次安装时写入 4 条演示数据，并在 `app_meta` 表记录初始化标记；此后删除全部药品也不会再次写入演示数据。
- 新增和移除药品时立即执行 SQL 写入，应用被强制停止或重启后，数据仍然保留；卸载应用会清除数据库。
- 全程不需要联网，不需要连接电脑上的 MySQL 或 MongoDB，也不需要新增网络权限。
