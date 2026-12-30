# 架构说明

## 模块边界

- `library`（仓颉 HAR 业务库）：`models`、`repositories`、`services`、`navigation` 契约和 `view_models`。该模块不依赖 UI 页面。
- `entry`（仓颉 HAP UI 外壳）：`views`、`navigation` 服务实现、`ioc` 装配、`ViewLocator` 和 `MainAbility`。UI 外壳依赖 `library`，业务库不被反向依赖。

## MVVM 与依赖注入

- 10 个独立页面组件：`OverviewPage`、`InventoryPage`、`EntryPage`、`PhotoPickerPage`、`SettingsPage`、`ProfilePage`、`PrivacyPage`、`DisclaimerPage`、`AboutPage`、`SystemAlbumPage`。
- 页面 ViewModel 使用 `@Observed` / `@Publish` 维护状态；页面只绑定 ViewModel 并转发操作。
- `ViewModelBase` 定义统一 `setParameter(ViewModelParameter)` 入口。由于仓颉 `@Observed` 类不能继承类或接口，页面 ViewModel 通过 `extend` 实现该接口。
- `ServiceCollection` 显式注册 Repository 与 I/O 服务，`build()` 构造服务对象图；页面 ViewModel 依赖通过 `@Observed` 生成的构造函数注入。
- `ServiceLocator` 是组合根的全局访问入口，页面通过它取得已装配的 ViewModel，不直接创建 Service。
- 使用的接口包括 `IItemRepository`、`IExpirationService`、`IItemValidationService`、`ISearchService`、`ICategoryService`、`IProfileStorage`、`IAvatarPickerService`、`IMedicineCaptureService`、`ISystemAlbumService`、`INavigationHost` 和导航服务接口。

## 导航

- 根导航：`RootNavigationService` 控制根状态。
- 菜单导航：`MenuNavigationService` 控制概览、清单、录入、设置四个标签。
- 内容导航：`ContentNavigationService` 控制个人资料、隐私与权限、免责声明、关于应用、本地照片选择和系统相册等内容的入栈/出栈。
- `MainViewModel` 持有 `menuIndex`、`contentStack` 和 `currentContentRoute`。
- 导航服务切换前通过 `IViewModelRegistry` 定位目标 ViewModel，再调用 `ViewModelBase.setParameter`；导航层不依赖具体 ViewModel 类型。
- `ViewLocator` 按路由映射页面组件。ArkUI 对已挂载子组件 `@Prop` 路由更新的当前限制下，UI 外壳使用当前内容路由作为 `ForEach` 的 key，路由变化时重新挂载 `ViewLocator`，保证从已有内容页继续入栈和逐层返回时视图同步。

## 数据与文件

- 药品：`expiry_keeper.db` 中的 `household_items` 表，字段 `id`、`name`、`category`、`quantity`、`expiry_date`、`status`、`production_date`；`app_meta` 保存初始化标记。
- 个人资料：用户首选项（Preferences），包含昵称、性别、身高、体重、头像 URI 和失败回滚。
- 本地照片：应用沙箱 `files/imported_photos`；通过 `scripts/import-local-photos.ps1` 导入。
- 头像：可从应用内已导入照片或系统媒体库中选择，并复制到应用沙箱 `profile_avatar_*`，保存个人资料后在重启时保留。
- 系统媒体库：`SystemAlbumService` 通过 `PhotoAccessHelper.getAssets` 读取图片；首次进入系统相册头像页时申请 `ohos.permission.READ_IMAGEVIDEO`。

## 外部识别

- 药品 OCR 由电脑端 `scripts/medicine_ocr_server.py` 提供服务，应用通过 HTTP `127.0.0.1:18765` 访问，依赖 `hdc rport` 反向映射和 DeepSeek 图片模型。
- 服务端校验请求大小、文件头、标签证据和日期字段；应用端再次解析并合并多张照片的结果。
- 系统相机不接入；系统相册头像选择在设备本地完成，不经过电脑端服务。

## 兼容性说明

- 当前仓颉 SDK 26.0 未暴露 `PhotoViewPicker` 的 Cangjie 声明；早期 ArkTS `avatar_picker` feature HAP 在当前仓颉入口中无法正确注册辅助 Ability，已从工程移除。
- 系统相册入口使用 `PhotoAccessHelper` 自建选择页，不是系统 `PhotoViewPicker` 原生界面；依赖受限权限 `ohos.permission.READ_IMAGEVIDEO`。模拟器已验证授权、读取和头像持久化；真机发布通常需要 ACL 签名配置。系统相机拍照入口尚未接入。
- 当前已在模拟器上验证页面导航、参数注入、本机照片选择、系统相册读取、头像保存和药品保存；真机签名和真实设备完整回归待完成。

## 测试

```powershell
tests/domain/run.ps1
tests/ocr/run.ps1
tests/navigation/run.ps1
python -m unittest discover -s tests -p "test_*.py" -v
```

当前自动化测试合计 132 项：领域/仓储 77、OCR 解析 26、导航架构 14、Python OCR 服务端 15。
