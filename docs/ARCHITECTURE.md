# 架构说明

## 分层职责

- `models`：家庭物品领域模型。
- `repositories`：数据访问抽象、ArkData RDB 持久化实现及内存兜底实现。
- `services`：临期判断等可独立测试的业务规则。
- `view_models`：页面状态、表单校验和用户操作。
- `views`：ArkUI 页面，不直接持有业务规则。

## 设计目标

项目使用接口隔离数据来源：

- `MainAbility.onWindowStageCreate` 在页面加载前调用 `initializeItemRepository(this.context)`。
- `RdbItemRepository` 使用 ArkData 关系型数据库保存 `HouseholdItem`，数据库文件为应用沙箱内的 `expiry_keeper.db`。
- `currentItemRepository()` 向 ViewModel 提供当前仓库；数据库初始化失败时回退到 `SampleItemRepository`，页面仍可打开。
- `HomeViewModel` 只依赖 `IItemRepository`，不感知 SQL 或数据库连接细节。

## 存储模型

- `household_items`：`id`、`name`、`category`、`quantity`、`expiry_date`、`status`。
- `app_meta`：保存首次初始化标记，避免用户删除数据后在下次启动时重新写入演示数据。
- 列表按 `expiry_date` 升序、`id` 升序查询，对应界面的临期优先展示。
- 数据仅存于应用沙箱，卸载应用即清除；项目不依赖 MySQL、MongoDB 或任何远程服务。
