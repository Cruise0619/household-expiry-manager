# 家庭医药箱：家庭药品保质期管理

面向 2026“仓颉杯”智能编程大赛的仓颉 HarmonyOS 应用。项目用于记录家庭药品的生产日期、有效期和数量，集中展示临期与过期药品，并通过照片识别辅助填写药品信息。

> 当前药品照片识别使用开发用电脑端服务：用户在应用内确认照片后，照片会发送到电脑上的 Python 服务，再由该服务调用 DeepSeek 识别文字。药品记录和个人资料仍保存在设备本机。该功能需要运行电脑服务、连接网络并使用 `hdc` 反向端口映射，不属于纯离线识别。

## 技术结构

- HarmonyOS 6.0.2(22)
- 仓颉工程配置 `cjc-version = 1.1.0`；本机 DevEco CLI 实测版本为 `1.2.0-beta.rc3`
- ArkUI 声明式界面
- MVVM：页面 View、页面 ViewModel、Repository、Service 分层
- `library`：仓颉 HAR 业务库，包含 Model、Repository、Service、导航契约和 ViewModel，供 UI 工程依赖
- `entry`：仓颉 HAP UI 外壳，包含主 Ability、ServiceCollection/ServiceLocator、三层导航实现、ViewLocator 和 10 个页面组件
- `scripts/medicine_ocr_server.py`：电脑端本地 OCR 服务，将照片发送给 DeepSeek 并校验返回字段
- `scripts/import-local-photos.ps1`：将电脑上的照片导入模拟器应用沙箱

## 架构

- **Library / UI 分离**：业务 Model、Repository、Service、导航契约和 ViewModel 放在独立 HAR 模块 `library`；`entry` 只保留 ArkUI 页面、导航服务实现、依赖注入装配和 ViewLocator。
- **MVVM**：每个页面有对应 ViewModel。`OverviewPage`、`InventoryPage`、`EntryPage`、`PhotoPickerPage`、`SettingsPage`、`ProfilePage`、`PrivacyPage`、`DisclaimerPage`、`AboutPage`、`SystemAlbumPage` 共 10 个页面组件；页面 ViewModel 不直接依赖具体 UI 或其他 ViewModel 类型。
- **构造函数注入**：`ServiceCollection` 集中注册 Repository 与 I/O 服务，`build()` 显式构造对象图；页面 ViewModel 的依赖通过仓颉 `@Observed` 自动生成的构造函数传入。`ServiceLocator` 是组合根（composition root）的全局访问入口，页面组件通过它取得已装配的页面 ViewModel，不直接创建服务。
- **仓颉适配说明**：`@Observed` 类不能继承其他类或接口，因此 `ViewModelBase` 以接口契约实现，页面 ViewModel 通过 `extend` 实现统一的 `setParameter(ViewModelParameter)` 入口，保持与原方案相同的参数注入语义。
- **三层导航**：`RootNavigationService` 负责根状态切换；`MenuNavigationService` 负责主菜单；`ContentNavigationService` 负责设置详情、个人资料、免责声明和照片选择等内容的返回栈。`MainViewModel` 持有内容栈。
- **导航参数注入**：导航服务切换前通过 `IViewModelRegistry` 找到目标 ViewModel 并调用 `setParameter`；导航层只依赖 `ViewModelBase` 接口。
- **ViewLocator**：`ViewLocator` 组件把路由映射为页面组件，页面组件再绑定各自 ViewModel；菜单和内容导航都通过该组件渲染页面。内容区域用当前路由作为 `ForEach` 的 key，确保在已有内容页中继续入栈/出栈时 `ViewLocator` 会随路由重新挂载。
- **I/O 服务化**：SQLite 仓储、个人资料首选项、头像照片导入、系统媒体库读取、本地照片集合和 OCR 请求均通过接口注入，网络识别在后台异步执行。药品识别照片来自应用内导入目录；头像支持本机导入照片和系统媒体库两种来源。

## 当前照片识别流程

```text
录入页
  →「选照片识别」/「本地照片」
  → 应用内照片选择页
  → 读取应用沙箱 imported_photos
  → 选择同一盒药品的 1 张或多张照片
  → 对每张照片依次请求 127.0.0.1:18765
  → hdc 反向端口映射
  → 电脑端 medicine_ocr_server.py
  → DeepSeek 逐张识别
  → 服务端字段校验
  → 仓颉端合并并再次解析
  → 填入药品名称、生产日期、有效期
```

- 录入页的两个按钮当前都打开应用内本地照片选择页；该页面不是系统相册，系统相册入口只用于个人头像。
- 照片必须先通过导入脚本放入应用沙箱；应用不会直接浏览电脑磁盘。
- 同一盒药品可以一次选择多张照片。应用逐张识别后合并药名、生产日期和有效期；不同照片出现冲突字段时不会自动填写，并提示人工核对。
- 用户确认后，照片会发送给电脑端服务，再发送给 DeepSeek。识别结果需要用户确认后才会保存。
- 识别成功时，只补充仍然为空的字段；识别期间用户手动填写的内容不会被覆盖。
- 识别失败或超时后，照片预览仍保留，用户可以对照照片手动填写。

## 已实现

- 独立业务库 HAR（`library`）与 UI 外壳（`entry`）双模块结构
- 基于接口的 ServiceCollection/ServiceLocator 依赖注入，页面 ViewModel 使用构造函数注入
- 根、菜单、内容三层服务化导航；导航切换前统一调用 `ViewModelBase.setParameter`
- 10 个独立页面组件和 `ViewLocator` 路由渲染
- 药品总数与临期概览
- 按到期时间排列的家庭药品清单，支持搜索、分类/状态筛选、编辑和移除
- 同一盒药品的本地照片多选、逐张电脑端 OCR 识别、字段合并与结果确认流程
- 从系统相册或应用内已导入照片中选择一张作为自定义头像，头像副本保存在应用沙箱并在重启后保留
- 药品名称、分类、数量与日期校验
- 生产日期和有效期支持文本输入及折叠日期选择器，分类和数量使用选择器与自由输入组合
- 概览、清单、录入、设置四标签导航
- 设置页提供个人资料、刷新数据、隐私与权限、免责声明和关于应用
- 纯仓颉临期状态计算服务
- 基于 ArkData 关系型数据库（SQLite）的本地药品数据持久化
- 个人资料通过用户首选项保存在本机

## 运行

1. 使用安装了 Cangjie Plugin 的 DevEco Studio 26.0.0.851 打开本目录。
2. 确认 SDK 为 HarmonyOS 6.0.2(22)；工程 `cjpm.toml` 的 `cjc-version` 为 1.1.0，当前 DevEco 工具链自带的命令行编译器为 `1.2.0-beta.rc3`。
3. 选择 `entry` 模块和 phone 模拟器（x86_64）或真机（arm64-v8a）。
4. 模拟器可直接运行 Debug；真机安装需先在 Project Structure > Signing Configs 配置签名。

> 如果模拟器使用热启动快照时报 `EMULATOR_SNAPSHOT_BOOT_FAILED`，模拟器会在部署过程中重启，DevEco 可能报 `00401017`/文件传输失败。请先在 Device Manager 中冷启动模拟器，等系统完全进入桌面后再点击 Run。

项目附带两套 ABI 的 `stdx`，可直接满足模拟器和真机构建。

安装时覆盖安装 `entry` 即可（勿卸载以免丢失本地数据）：

```powershell
hdc install -r entry/build/default/outputs/default/entry-default-unsigned.hap
```

> 如果 PowerShell 提示“无法将 hdc 识别为 cmdlet”，说明 DevEco 工具链没有加入系统 PATH。可以临时把工具链目录加入当前会话，或直接使用完整路径：
>
> ```powershell
> $env:Path += ';D:\Program Files\DevEco Studio\sdk\default\openharmony\toolchains'
> hdc rport tcp:18765 tcp:18765
> & 'D:\Program Files\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe' list targets
> ```
>
> 临时加入 PATH 只对当前 PowerShell 窗口有效；需要长期使用时，请在系统环境变量或 DevEco Studio 的终端中配置。

> 早期版本曾包含 `avatar_picker` 这个 ArkTS feature HAP。它不兼容当前仓颉入口，无法正确注册辅助 Ability；相关模块已从工程移除。当前头像入口使用应用内本机照片或通过仓颉 `PhotoAccessHelper` 读取的系统媒体库。

## 启动电脑端识别服务（开发用）

服务端默认读取电脑上的 `~/.codex/vision-private.json`，配置需要包含：

```json
{
  "api_key": "你的 DeepSeek API Key",
  "base_url": "https://api.deepseek.com",
  "model": "支持图片输入的模型名"
}
```

启动步骤：

```powershell
python -m pip install openai
python scripts/medicine_ocr_server.py
```

另开一个终端，把模拟器上的 `127.0.0.1:18765` 映射到电脑上的服务：

```powershell
hdc rport tcp:18765 tcp:18765
```

要点：

- 服务只监听电脑的 `127.0.0.1:18765`，API Key 只保存在电脑的私有配置中。
- 模型必须支持图片输入。
- 当前应用通过 `ohos.permission.INTERNET` 访问这个本机端口；没有电脑服务或没有映射时，识别会失败并提示用户手动填写。
- 服务端限制单张图片不超过 8 MB，只接受 JPEG/PNG，并且同一时间只处理一个识别请求。
- 服务端不记录照片内容和模型响应。
- 如果应用提示“无法连接电脑识别服务或请求超时”，先确认电脑服务仍在运行，并且 `hdc fport ls` 中仍能看到 `tcp:18765` 的反向映射；模拟器重启或 hdc 重连后映射会丢失，需要重新执行 `hdc rport tcp:18765 tcp:18765`。
- 如果应用提示“识别服务暂不可用”，说明设备已经连到电脑端服务，但电脑服务调用模型失败；先重启电脑端的 `medicine_ocr_server.py`，再检查 `~/.codex/vision-private.json` 中的 API Key、模型名和电脑网络。服务长时间运行后如果持续返回 502，也可以先重启服务再试。

## 导入本地照片

先安装并启动 debug 版应用，然后运行：

```powershell
./scripts/import-local-photos.ps1 -SourceDirectory 'D:\Desktop\quanzhan\picture'
```

- 脚本只导入目录中的 JPG、JPEG、PNG 文件，并写入应用沙箱的 `imported_photos` 目录。
- 导入后，在应用「录入」页点击「本地照片」或「选照片识别」，再点击「刷新照片」。
- 本机照片头像入口：打开「设置 → 个人信息」，点击「从本机已导入照片选择」，在本地照片选择页选择一张并确认，再点击「保存个人资料」。
- 系统相册头像入口：打开「设置 → 个人信息」，点击「从系统相册选择头像」。首次使用会弹出读取图片和视频的权限请求；允许后列出设备媒体库中的图片，选择一张并确认，再点击「保存个人资料」。
- 系统相册入口通过 `PhotoAccessHelper.getAssets` 读取媒体库并自行绘制选择列表，不是系统 `PhotoViewPicker` 的原生界面。`READ_IMAGEVIDEO` 在当前系统中属于受限权限，模拟器设备已验证授权和读取流程，真机发布通常需要额外的 ACL 签名配置。
- 请保持只有一个目标设备在线；默认设备用户为 100，其他用户可传 `-UserId`。
- 导入的照片不打包进 HAP，也不提交到 Git。卸载应用或清除应用数据会删除导入照片和药品数据。
- 当前仓颉 SDK 26.0 未暴露 `PhotoViewPicker` 的 Cangjie 声明；应用不申请相机权限。

## 本地数据持久化

- 应用启动时在 `MainAbility.onWindowStageCreate` 中通过 `ServiceCollection` 构建 `RdbItemRepository` 等服务并初始化 `ServiceLocator`，页面加载前完成依赖注入。
- 药品数据保存在应用沙箱内的 SQLite 数据库 `expiry_keeper.db` 中，核心表为 `household_items`；旧版本升级时通过检测并新增 `production_date` 字段保留已有记录。
- 个人资料（昵称、头像、性别、身高、体重）保存在本机用户首选项中，与药品数据库分开管理。
- 新增、修改和移除药品时立即执行 SQL 写入，应用被强制停止或重启后数据仍然保留；卸载应用会清除数据库和个人资料。
- 药品记录本身不上传到电脑端或 DeepSeek；只有用户确认用于识别的照片会进入识别请求。

## 日期与识别校验

- OCR 按明确标签分别提取生产日期（生产日期/生产时间/制造日期/MFG/MFD）和有效期至（有效期至/失效日期/到期日期/过期日期/EXP）。
- 支持年优先的中文、横杠、点、斜杠及八位数字日期。
- 生产日期为选填字段，支持核对、编辑和本地保存；升级时为旧记录增加空字段，不删除原数据。
- 无标签日期、批号、月份不完整、无效日期或冲突日期不自动填写；不通过保质期推算到期日。生产日期不得晚于有效期至。
- 服务端和仓颉端都会校验模型返回内容；未识别到清晰字段时不会自动补全。

## 隐私与权限

- 应用申请 `ohos.permission.INTERNET`，仅用于访问电脑端识别服务。
- 应用声明 `ohos.permission.READ_IMAGEVIDEO`，仅在用户主动打开“系统相册”头像入口时申请，用户允许后读取设备媒体库中的图片用于选择头像；药品 OCR 不使用该权限。
- 药品记录和个人资料保存在本机应用沙箱，不提供云同步或云端备份。
- 药品照片来自应用内导入的本地照片；头像可来自本机导入照片或系统相册。系统相册中的照片不会被发送到电脑端或云端。应用不申请相机权限。
- OCR 结果需要人工核对并确认后才会写入医药箱。
- 头像只是从所选照片复制出的应用私有副本，不会上传到电脑端或云端。

## 验证状态（2026-12-30）

- `entry` 与 `library` 构建通过，HAP 生成成功。
- 自动化测试共 132 项通过：领域/仓储 77、OCR 解析 26、导航架构 14、Python OCR 服务端 15。
- Python OCR 服务端测试使用模拟识别器，不访问真实模型。
- 仓颉领域/仓储测试、OCR 文本解析测试和导航架构测试全部通过；包含跨照片字段合并、跨照片名称冲突解析、菜单/内容/根导航的参数注入顺序、头像单选参数和系统相册参数测试。
- 在模拟器上验证了独立页面组件渲染、菜单切换、列表到编辑页的参数注入、设置详情/照片选择页的打开与逐层返回、照片选择、编辑药品保存，以及在个人信息页从本机照片选择头像、保存并在重启后保留。修复中还确定了内容页内继续导航时 `ViewLocator` 需要按路由重新挂载。
- 已验证系统相册头像入口：请求并允许 `READ_IMAGEVIDEO` 后读取到媒体库图片，选择一张、保存个人资料并重启应用，头像仍保留；测试后已恢复原来的 🏡 头像。
- 已用两张测试照片验证电脑端 OCR：第一张返回药品名称，第二张返回有效期；应用内多选后两张照片的字段成功合并填入表单。
- 真机签名和真实设备回归尚未完成；系统相机拍照入口尚未接入。系统相册头像入口依赖受限的照片读取权限，真机发布可能需要 ACL 签名；药品识别照片仍使用应用内导入目录。

## 测试命令

```powershell
tests/domain/run.ps1
tests/ocr/run.ps1
tests/navigation/run.ps1
python -m unittest discover -s tests -p "test_*.py" -v
```
