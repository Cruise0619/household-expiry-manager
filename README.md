# 家庭医药箱：家庭药品保质期管理

面向 2026“仓颉杯”智能编程大赛的仓颉 HarmonyOS 应用。项目用于记录家庭药品的生产日期、有效期和数量，集中展示临期与过期药品，并通过照片识别辅助填写药品信息。

> 当前药品照片识别使用开发用电脑端服务：用户在应用内确认照片后，照片会发送到电脑上的 Python 服务，再由该服务调用 DeepSeek 识别文字。药品记录和个人资料仍保存在设备本机。该功能需要运行电脑服务、连接网络并使用 `hdc` 反向端口映射，不属于纯离线识别。

## 技术结构

- HarmonyOS 6.0.2(22)
- Cangjie 1.1.0
- ArkUI 声明式界面
- MVVM：View、ViewModel、Repository、Service 分层
- `entry`：仓颉主应用，承载界面、药品数据、个人资料、照片选择和 OCR 请求
- `avatar_picker`：ArkTS feature HAP，用于个人头像选择；旧的 `MedicineCaptureAbility` 仍保留在模块中，但当前药品识别流程不再使用
- `scripts/medicine_ocr_server.py`：电脑端本地 OCR 服务，将照片发送给 DeepSeek 并校验返回字段
- `scripts/import-local-photos.ps1`：将电脑上的照片导入模拟器应用沙箱

## 当前照片识别流程

```text
录入页
  →「选照片识别」/「本地照片」
  → 应用内照片选择页
  → 读取应用沙箱 imported_photos
  → 选择并确认照片
  → Cangjie HTTP 客户端请求 127.0.0.1:18765
  → hdc 反向端口映射
  → 电脑端 medicine_ocr_server.py
  → DeepSeek 识别
  → 服务端字段校验
  → 仓颉端再次解析
  → 填入药品名称、生产日期、有效期
```

- 两个按钮当前都打开应用内本地照片选择页；该页面不是系统相册。
- 照片必须先通过导入脚本放入应用沙箱；应用不会直接浏览电脑磁盘。
- 用户确认后，所选照片会发送给电脑端服务，再发送给 DeepSeek。识别结果需要用户确认后才会保存。
- 识别成功时，只补充仍然为空的字段；识别期间用户手动填写的内容不会被覆盖。
- 识别失败或超时后，照片预览仍保留，用户可以对照照片手动填写。

## 已实现

- 药品总数与临期概览
- 按到期时间排列的家庭药品清单，支持搜索、分类/状态筛选、编辑和移除
- 应用内本地照片选择、电脑端 OCR 解析与结果确认流程
- 药品名称、分类、数量与日期校验
- 生产日期和有效期支持文本输入及折叠日期选择器，分类和数量使用选择器与自由输入组合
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

安装时建议同时包含两个模块（覆盖安装，勿卸载以免丢失本地数据）：

```powershell
hdc install -r entry/build/default/outputs/default/entry-default-unsigned.hap avatar_picker/build/default/outputs/default/avatar_picker-default-unsigned.hap
```

如果当前只验证本地照片识别，也可以只安装 `entry`；头像选择仍依赖 `avatar_picker`。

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

## 导入本地照片

先安装并启动 debug 版应用，然后运行：

```powershell
./scripts/import-local-photos.ps1 -SourceDirectory 'D:\Desktop\quanzhan\picture'
```

- 脚本只导入目录中的 JPG、JPEG、PNG 文件，并写入应用沙箱的 `imported_photos` 目录。
- 导入后，在应用「录入」页点击「本地照片」或「选照片识别」，再点击「刷新照片」。
- 请保持只有一个目标设备在线；默认设备用户为 100，其他用户可传 `-UserId`。
- 导入的照片不打包进 HAP，也不提交到 Git。卸载应用或清除应用数据会删除导入照片和药品数据。
- 该入口主要用于开发验证，不是完整的生产相册功能。

## 本地数据持久化

- 应用启动时在 `MainAbility.onWindowStageCreate` 中创建 `RdbItemRepository`，页面加载前完成数据库初始化。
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
- 药品记录和个人资料保存在本机应用沙箱，不提供云同步或云端备份。
- 当前药品照片来自应用内导入的本地照片；用户确认后，照片会经电脑端服务发送给 DeepSeek。不会申请持续的相机或相册读取权限。
- 头像选择设计上通过系统照片选择器完成，由 `avatar_picker` 辅助模块处理；该链路尚未通过端到端验收。
- OCR 结果需要人工核对并确认后才会写入医药箱。

## 验证状态（2026-12-30）

- Python OCR 服务端测试 15 项通过；测试使用模拟识别器，不访问真实模型。
- 仓颉领域/仓储测试和 OCR 文本解析测试通过。
- `entry` 构建通过；本地照片导入、列表、选择和确认后预览已在模拟器验证。
- 真实照片通过电脑服务调用 DeepSeek 的端到端识别尚未验证。
- 真机签名、头像选择链路和药品识别的完整系统相机/相册路径尚未通过端到端验收。当前药品识别不使用系统相机、系统相册或 ArkTS 药品识别助手，但旧代码仍保留在仓库中。

## 测试命令

```powershell
tests/domain/run.ps1
tests/ocr/run.ps1
python -m unittest tests.test_medicine_ocr_server -v
```
