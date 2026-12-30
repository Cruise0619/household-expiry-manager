package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_entry.models.*
import ohos_app_cangjie_entry.view_models.*
import std.time.DateTime
import std.time.Month

@Entry
@Component
public class EntryView {
    @State var viewModel: HomeViewModel = HomeViewModel()
    @State var tabIndex: Int32 = 0
    @State var datePickerOpen: Bool = false
    let tabsController: TabsController = TabsController()

    protected override func aboutToAppear(): Unit {
        viewModel.refreshItems()
    }

    protected override func onPageShow(): Unit {
        viewModel.refreshItems()
    }

    func openEntry(): Unit {
        tabIndex = 2
        tabsController.changeIndex(2)
    }

    func statusColor(item: HouseholdItem): Color {
        if (item.status == "状态良好") { Color(0x24735B) } else { Color(0xA94427) }
    }

    func choiceColor(selected: Bool): Color {
        if (selected) { Color(0x176B55) } else { Color(0xE5EDE8) }
    }

    func choiceText(selected: Bool): Color {
        if (selected) { Color.White } else { Color(0x38584B) }
    }

    @Builder
    func sectionHeading(title: String, subtitle: String) {
        Column(space: 6) {
            Text(title).fontSize(24).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30))
            Text(subtitle).fontSize(13).fontColor(Color(0x61766B))
        }.width(100.percent).alignItems(HorizontalAlign.Start)
    }

    @Builder
    func categoryChoice(label: String, filter: Bool) {
        Button(label).fontSize(12).height(40).layoutWeight(1)
            .backgroundColor(choiceColor(if (filter) { viewModel.selectedCategory == label } else { viewModel.category == label }))
            .fontColor(choiceText(if (filter) { viewModel.selectedCategory == label } else { viewModel.category == label }))
            .onClick({ _ =>
                if (filter) { viewModel.chooseCategory(label) } else { viewModel.category = label; viewModel.confirmRecognition(false) }
            })
    }

    @Builder
    func statusChoice(label: String) {
        Button(label).fontSize(13).height(40).layoutWeight(1)
            .backgroundColor(choiceColor(viewModel.selectedStatus == label))
            .fontColor(choiceText(viewModel.selectedStatus == label))
            .onClick({ _ => viewModel.chooseStatus(label) })
    }

    @Builder
    func overviewPage() {
        Scroll {
            Column(space: 16) {
                Column(space: 12) {
                    Text("每一份安心，都有迹可循").fontSize(23).fontWeight(FontWeight.Bold).fontColor(Color.White)
                    Text("${viewModel.todayText} · 家庭药品日常管理").fontSize(13).fontColor(Color(0xC6E2D5))
                    Row(space: 12) {
                        Column(space: 3) {
                            Text("${viewModel.totalCount}").fontSize(36).fontWeight(FontWeight.Bold).fontColor(Color.White)
                            Text("已登记药品").fontSize(12).fontColor(Color(0xC6E2D5))
                        }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                        Column(space: 3) {
                            Text("${viewModel.safeCount}").fontSize(36).fontWeight(FontWeight.Bold).fontColor(Color.White)
                            Text("有效期正常").fontSize(12).fontColor(Color(0xC6E2D5))
                        }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                    }.width(100.percent).margin(top: 4)
                    Button("＋ 登记一份药品").height(48).width(100.percent)
                        .fontSize(16).fontColor(Color(0x163C30)).backgroundColor(Color(0xE3F2BD))
                        .onClick({ _ => viewModel.startNewItem(); openEntry() })
                }.width(100.percent).alignItems(HorizontalAlign.Start).padding(22)
                    .backgroundColor(Color(0x176B55)).borderRadius(22)
                Row(space: 12) {
                    Column(space: 6) {
                        Text("${viewModel.expiredCount}").fontSize(28).fontWeight(FontWeight.Bold).fontColor(Color(0xA94427))
                        Text("已经过期").fontSize(13).fontColor(Color(0x815347))
                    }.layoutWeight(1).padding(18).backgroundColor(Color(0xFFF0E9)).borderRadius(18)
                    Column(space: 6) {
                        Text("${viewModel.expiringCount}").fontSize(28).fontWeight(FontWeight.Bold).fontColor(Color(0x8B651D))
                        Text("7 天内到期").fontSize(13).fontColor(Color(0x796946))
                    }.layoutWeight(1).padding(18).backgroundColor(Color(0xFAF2DA)).borderRadius(18)
                }.width(100.percent)
                Column(space: 12) {
                    Row {
                        Text("需要关注").fontSize(18).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30))
                        Blank()
                        Text("最早到期优先").fontSize(12).fontColor(Color(0x61766B))
                    }.width(100.percent)
                    if (viewModel.totalCount == 0) {
                        Text("医药箱还是空的").fontSize(17).fontWeight(FontWeight.Medium).fontColor(Color(0x38584B)).margin(top: 16)
                        Text("从家里常备的一盒药开始，登记名称与有效期。")
                            .fontSize(14).fontColor(Color(0x61766B)).margin(bottom: 16)
                    } else if (viewModel.urgentCount == 0) {
                        Text("已登记药品暂无临期或过期").fontSize(16).fontColor(Color(0x24735B)).margin(top: 12)
                        Text("也请定期检查包装、储存条件及开封后的使用期限。")
                            .fontSize(13).fontColor(Color(0x61766B)).margin(bottom: 12)
                    } else {
                        ForEach(viewModel.items, itemGeneratorFunc: { item: HouseholdItem, index: Int64 =>
                            if (item.status != "状态良好") {
                                Column(space: 6) {
                                    Row(space: 10) {
                                        Text(item.name).fontSize(16).fontWeight(FontWeight.Medium).fontColor(Color(0x163C30)).layoutWeight(1)
                                        Text(item.status).fontSize(12).fontColor(statusColor(item))
                                    }.width(100.percent)
                                    Text("有效期至 ${item.expiryDate} · ${item.quantity}")
                                        .fontSize(12).fontColor(Color(0x61766B))
                                    Button("查看 / 编辑").height(36).fontSize(12)
                                        .backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B))
                                        .onClick({ _ => viewModel.beginEdit(index); openEntry() })
                                }.width(100.percent).alignItems(HorizontalAlign.Start).padding(12)
                                    .backgroundColor(Color(0xF6F8F4)).borderRadius(12)
                            }
                        })
                    }
                    if (viewModel.invalidDateCount > 0) {
                        Text("有 ${viewModel.invalidDateCount} 份药品的日期需要补全或修正。")
                            .fontSize(13).fontColor(Color(0xA94427))
                    }
                }.width(100.percent).padding(18).backgroundColor(Color.White).borderRadius(18)
                Text("有效期提醒不代表用药建议。过期药品请停止使用，处方药请遵医嘱。")
                    .fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
            }.width(100.percent).padding(left: 18, right: 18, top: 8, bottom: 28)
        }.scrollBar(BarState.Off)
    }

    @Builder
    func listPage() {
        Column(space: 12) {
            sectionHeading("家里的药，都在这里", "搜索、筛选并核对每份药品的有效期")
            TextInput(text: viewModel.searchText, placeholder: "搜索药品名称、分类")
                .height(48).backgroundColor(Color.White).borderRadius(14)
                .onChange({ value: String => viewModel.search(value) })
            Row(space: 6) {
                categoryChoice("全部", true)
                categoryChoice("感冒用药", true)
                categoryChoice("退烧止痛", true)
            }.width(100.percent)
            Row(space: 6) {
                categoryChoice("外用药", true)
                categoryChoice("医疗用品", true)
                categoryChoice("其他药品", true)
            }.width(100.percent)
            Row(space: 6) {
                statusChoice("全部")
                statusChoice("需处理")
                statusChoice("正常")
            }.width(100.percent)
            Row {
                Text("找到 ${viewModel.filteredCount} 份药品").fontSize(12).fontColor(Color(0x61766B))
                Blank()
                Button("刷新").height(36).fontSize(12).backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B))
                    .onClick({ _ => viewModel.refreshItems() })
            }.width(100.percent)
            if (viewModel.saveMessage != "") {
                Text(viewModel.saveMessage).fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
            }
            if (viewModel.filteredCount == 0) {
                Column(space: 10) {
                    Text("暂无符合条件的药品").fontSize(18).fontWeight(FontWeight.Medium).fontColor(Color(0x38584B))
                    Text("试试其他关键词或分类，也可以登记新的药品。")
                        .fontSize(13).fontColor(Color(0x61766B))
                    Button("登记药品").height(44).backgroundColor(Color(0x176B55))
                        .onClick({ _ => viewModel.startNewItem(); openEntry() })
                }.width(100.percent).padding(22).backgroundColor(Color.White).borderRadius(18)
            }
            List(space: 12) {
                ForEach(viewModel.items, itemGeneratorFunc: { item: HouseholdItem, index: Int64 =>
                    if (viewModel.matchesFilter(item)) {
                        ListItem {
                            Column(space: 10) {
                                Row(space: 10) {
                                    Text(item.name).fontSize(18).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30)).layoutWeight(1)
                                    Text(item.status).fontSize(12).fontColor(statusColor(item))
                                }.width(100.percent)
                                Text("${item.category} · ${item.quantity}").fontSize(13).fontColor(Color(0x61766B)).width(100.percent)
                                if (item.productionDate != "") {
                                    Text("生产日期  ${item.productionDate}").fontSize(14).fontColor(Color(0x38584B)).width(100.percent)
                                }
                                Text("有效期至  ${item.expiryDate}").fontSize(14).fontColor(Color(0x38584B)).width(100.percent)
                                if (viewModel.pendingDeleteId == item.id) {
                                    Text("确认移除这份药品？移除后无法撤销。")
                                        .fontSize(13).fontColor(Color(0xA94427)).width(100.percent)
                                    Row(space: 10) {
                                        Button("取消").height(40).layoutWeight(1).backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B))
                                            .onClick({ _ => viewModel.cancelDelete() })
                                        Button("确认移除").height(40).layoutWeight(1).backgroundColor(Color(0xA94427))
                                            .onClick({ _ => viewModel.confirmDelete() })
                                    }.width(100.percent)
                                } else {
                                    Row(space: 10) {
                                        Button("编辑信息").height(40).layoutWeight(1).backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B))
                                            .onClick({ _ => viewModel.beginEdit(index); openEntry() })
                                        Button("移除").height(40).backgroundColor(Color(0xFFF0E9)).fontColor(Color(0xA94427))
                                            .onClick({ _ => viewModel.requestDelete(index) })
                                    }.width(100.percent)
                                }
                            }.width(100.percent).padding(18).backgroundColor(Color.White).borderRadius(18)
                        }
                    }
                })
            }.layoutWeight(1).scrollBar(BarState.Off)
        }.width(100.percent).height(100.percent).padding(left: 18, right: 18, top: 8, bottom: 16)
    }

    @Builder
    func entryPage() {
        if (viewModel.localPhotoPickerOpen) {
            Scroll {
                Column(space: 16) {
                    sectionHeading("选择本地照片", "选择已导入的药盒照片，预览后确认")
                    Row(space: 12) {
                        Button("返回录入").onClick({ _ => viewModel.localPhotoPickerOpen = false })
                        Button("刷新照片").onClick({ _ => viewModel.openLocalPhotos() })
                    }
                    Text("这是已导入应用的本地照片，不是系统相册。电脑新增照片需先导入模拟器。")
                        .fontSize(13).fontColor(Color(0x61766B)).width(100.percent)
                    if (viewModel.localPhotoMessage != "") {
                        Text(viewModel.localPhotoMessage).fontSize(14).fontColor(Color(0xA94427))
                    }
                    if (viewModel.localPhotos.size == 0) {
                        Text("暂无照片，请先导入 JPG 或 PNG 图片，再点击刷新照片。")
                            .fontSize(16).padding(24)
                    }
                    ForEach(viewModel.localPhotos, itemGenerator: { uri: String, index: Int64 =>
                        Column(space: 8) {
                            Image(uri).width(100.percent).height(170).objectFit(ImageFit.Contain)
                            Button(if (viewModel.selectedLocalPhoto == uri) { "已选中照片 ${index + 1}" } else { "选择照片 ${index + 1}" })
                                .backgroundColor(Color(0x176B55)).fontColor(Color.White)
                                .onClick({ _ => viewModel.selectedLocalPhoto = uri })
                        }.width(100.percent).padding(12).backgroundColor(Color.White).borderRadius(16)
                    })
                    if (viewModel.selectedLocalPhoto != "") {
                        Text("确认后将通过电脑服务把所选照片发送给 DeepSeek，并清空原药品名称和日期后自动填写。识别结果请核对，空白字段需手动补全。")
                            .fontSize(13).fontColor(Color(0x61766B))
                        Button("使用照片并识别").width(100.percent).height(48)
                            .backgroundColor(Color(0x176B55)).fontColor(Color.White)
                            .onClick({ _ => viewModel.useLocalPhoto() })
                    }
                }.width(100.percent).padding(18)
            }.width(100.percent).height(100.percent)
        } else {
            entryFormPage()
        }
    }

    @Builder
    func entryFormPage() {
        Scroll {
            Column(space: 14) {
                sectionHeading(if (viewModel.editingId >= 0) { "更新药品信息" } else { "登记一份安心" }, "选择药盒照片辅助填写，或直接手动录入")
                if (viewModel.editingId >= 0) {
                    Button("取消编辑 · 新建登记").height(40).backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B))
                        .onClick({ _ => viewModel.cancelEdit() })
                }
                Column(space: 12) {
                    Text("01  选择药盒照片").fontSize(17).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30)).width(100.percent)
                    Text("拍清药品名称与有效期，避免反光。它们通常在药盒不同侧面，请以实物为准。")
                        .fontSize(13).fontColor(Color(0x61766B)).width(100.percent)
                    Row(space: 10) {
                        Button(if (viewModel.captureBusy) { "处理中…" } else { "选照片识别" })
                            .height(48).layoutWeight(1).fontSize(15).backgroundColor(Color(0x176B55))
                            .enabled(!viewModel.captureBusy)
                            .onClick({ _ => viewModel.recognizeMedicinePhoto() })
                        Button("本地照片").height(48).layoutWeight(1).fontSize(15)
                            .backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B))
                            .enabled(!viewModel.captureBusy)
                            .onClick({ _ => viewModel.chooseMedicinePhoto() })
                    }.width(100.percent)
                    Text(viewModel.photoState).fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
                    if (viewModel.photoUri != "") {
                        Image(viewModel.photoUri).width(100.percent).height(180).objectFit(ImageFit.Contain).borderRadius(12)
                    }
                    if (viewModel.recognitionWarning != "") {
                        Text(viewModel.recognitionWarning).fontSize(13).fontColor(Color(0xA94427)).width(100.percent)
                    }
                    if (viewModel.recognitionText != "") {
                        Text("识别原文 · 请对照药盒核查").fontSize(13).fontWeight(FontWeight.Bold).fontColor(Color(0x38584B)).width(100.percent)
                        Text(viewModel.recognitionText).fontSize(13).fontColor(Color(0x61766B)).width(100.percent)
                    }
                }.width(100.percent).padding(18).backgroundColor(Color.White).borderRadius(18)
                Column(space: 12) {
                    Text("02  核对并补全信息").fontSize(17).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30)).width(100.percent)
                    Text("药品名称 *").fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
                    TextInput(text: viewModel.itemName, placeholder: "按药盒填写完整名称")
                        .height(48).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                        .onChange({ value: String => viewModel.itemName = value; viewModel.confirmRecognition(false) })
                    Text("药品分类 *").fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
                    TextPicker(range: viewModel.formCategoryOptions(), selected: viewModel.categoryIndex())
                        .height(150).width(100.percent).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                        .onChange({ value: String, _: UInt32 => viewModel.chooseFormCategory(value) })
                    Text("生产日期（选填）").fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
                    TextInput(text: viewModel.productionDate, placeholder: "例如 2026-08-31；未标注可留空")
                        .height(48).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                        .onChange({ value: String => viewModel.productionDate = value; viewModel.confirmRecognition(false) })
                    Text("有效期至 *").fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
                    TextInput(text: viewModel.expiryDate, placeholder: "请填写有效期，如 2027-08-31")
                        .height(48).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                        .onChange({ value: String => viewModel.enterExpiryDate(value) })
                    Button(if (datePickerOpen) { "收起日期选择器" } else { "滚动选择日期" })
                        .height(40).fontSize(13).backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B))
                        .onClick({ _ => datePickerOpen = !datePickerOpen })
                    if (datePickerOpen) {
                    DatePicker(
                        start: DateTime.of(year: 2000, month: Month.of(1), dayOfMonth: 1),
                        end: DateTime.of(year: 2100, month: Month.of(12), dayOfMonth: 31),
                        selected: viewModel.expiryDateTime()
                    ).lunar(false).height(170).width(100.percent).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                        .onDateChange({ value => viewModel.chooseExpiryDate(value.year, value.month.toInteger(), value.dayOfMonth) })
                    }
                    Text("上下滑动选择有效期，不要误填生产日期。仅标注年月时，请先核对包装说明；状态会根据日期自动计算。")
                        .fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                    Text("数量与单位 *").fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
                    Row(space: 10) {
                        Column(space: 4) {
                            Text("数量").fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                            TextInput(text: viewModel.quantityAmount, placeholder: "例如 7 或 0.5")
                                .height(48).width(100.percent).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                                .onChange({ value: String => viewModel.chooseQuantityAmount(value) })
                        }.layoutWeight(1)
                        Column(space: 4) {
                            Text("单位").fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                            TextPicker(range: viewModel.unitOptions, selected: viewModel.unitIndex())
                                .height(150).width(100.percent).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                                .onChange({ value: String, _: UInt32 => viewModel.chooseQuantityUnit(value) })
                        }.layoutWeight(1)
                    }.width(100.percent)
                }.width(100.percent).padding(18).backgroundColor(Color.White).borderRadius(18)
                if (viewModel.hasRecognitionDraft) {
                    Column(space: 10) {
                        Text("识别可能出错，保存前必须人工核对名称和有效期。")
                            .fontSize(13).fontColor(Color(0x815347)).width(100.percent)
                        Button(if (viewModel.recognitionConfirmed) { "✓ 已对照实物核对 · 点击取消" } else { "我已对照药盒，确认信息无误" })
                            .height(46).width(100.percent).fontSize(13)
                            .backgroundColor(choiceColor(viewModel.recognitionConfirmed))
                            .fontColor(choiceText(viewModel.recognitionConfirmed))
                            .onClick({ _ => viewModel.confirmRecognition(!viewModel.recognitionConfirmed) })
                    }.width(100.percent).padding(16).backgroundColor(Color(0xFFF0E9)).borderRadius(16)
                }
                if (viewModel.saveMessage != "") {
                    Text(viewModel.saveMessage).fontSize(14).fontColor(Color(0x38584B)).width(100.percent)
                        .padding(14).backgroundColor(Color(0xE5EDE8)).borderRadius(12)
                }
                Button(if (viewModel.editingId >= 0) { "保存修改" } else { "加入家庭医药箱" })
                    .width(100.percent).height(52).fontSize(17).backgroundColor(Color(0x176B55)).borderRadius(14)
                    .enabled(!viewModel.isBusy && !viewModel.captureBusy && (!viewModel.hasRecognitionDraft || viewModel.recognitionConfirmed))
                    .onClick({ _ => viewModel.saveItem() })
                Text("照片识别仅辅助录入，不用于判断药品真伪、适应症或服用剂量。")
                    .fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
            }.width(100.percent).padding(left: 18, right: 18, top: 8, bottom: 30)
        }.scrollBar(BarState.Off)
    }

    @Builder
    func detailHeader(title: String) {
        Row(space: 12) {
            Button("‹ 返回").height(36).fontSize(13).backgroundColor(Color(0xE5EDE8))
                .fontColor(Color(0x38584B))
                .onClick({ _ => viewModel.closeSettingsDetail() })
            Text(title).fontSize(22).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30))
        }.width(100.percent)
    }

    @Builder
    func infoCard(title: String, content: String) {
        Column(space: 8) {
            Text(title).fontSize(16).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30))
            Text(content).fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
        }.width(100.percent).padding(16).backgroundColor(Color.White).borderRadius(18)
    }

    @Builder
    func settingsRow(title: String, subtitle: String, action: String) {
        Row(space: 12) {
            Column(space: 4) {
                Text(title).fontSize(16).fontWeight(FontWeight.Medium).fontColor(Color(0x163C30))
                if (subtitle != "") {
                    Text(subtitle).fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                }
            }.alignItems(HorizontalAlign.Start).layoutWeight(1)
            Text("›").fontSize(24).fontColor(Color(0xA9B5AF))
        }.width(100.percent).padding(left: 16, right: 16, top: 14, bottom: 14)
            .onClick({ _ =>
                if (action == "refresh") { viewModel.refreshData() } else { viewModel.openSettingsDetail(action) }
            })
    }

    @Builder
    func avatarBadge(size: Float64) {
        if (viewModel.hasCustomAvatar()) {
            Image(viewModel.avatarSymbol).width(size).height(size)
                .objectFit(ImageFit.Cover).borderRadius(size / 2.0)
        } else {
            Row {
                Text(viewModel.avatarSymbol).fontSize(size / 2.0)
            }.width(size).height(size).justifyContent(FlexAlign.Center)
                .backgroundColor(Color(0xEAF0DF)).borderRadius(size / 2.0)
        }
    }

    @Builder
    func avatarChoice(label: String) {
        Button(label).layoutWeight(1).height(44).fontSize(22)
            .backgroundColor(choiceColor(viewModel.avatarSymbol == label))
            .onClick({ _ => viewModel.chooseProfileAvatar(label) })
    }

    @Builder
    func genderChoice(label: String) {
        Button(label).layoutWeight(1).height(40).fontSize(13)
            .backgroundColor(choiceColor(viewModel.gender == label))
            .fontColor(choiceText(viewModel.gender == label))
            .onClick({ _ => viewModel.chooseProfileGender(label) })
    }

    @Builder
    func settingsHomePage() {
        Scroll {
            Column(space: 16) {
                sectionHeading("设置", "管理个人资料、隐私和本机数据")
                Row(space: 12) {
                    avatarBadge(64.0)
                    Column(space: 4) {
                        Text(viewModel.nickname).fontSize(18).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30))
                        Text(viewModel.profileSummary()).fontSize(12).fontColor(Color(0x61766B))
                    }.alignItems(HorizontalAlign.Start).layoutWeight(1)
                    Text("›").fontSize(24).fontColor(Color(0xA9B5AF))
                }.width(100.percent).padding(16).backgroundColor(Color.White).borderRadius(18)
                    .onClick({ _ => viewModel.openSettingsDetail("profile") })
                Column(space: 0) {
                    settingsRow("刷新数据",
                        if (viewModel.refreshMessage != "") { viewModel.refreshMessage } else { "重新读取本机数据并更新有效期状态" },
                        "refresh")
                    Divider().color(Color(0xEDF2EE)).strokeWidth(1)
                    settingsRow("隐私与权限", "照片识别、网络和本机数据的处理方式", "privacy")
                    Divider().color(Color(0xEDF2EE)).strokeWidth(1)
                    settingsRow("免责声明", "识别结果与用药信息仅供参考", "disclaimer")
                    Divider().color(Color(0xEDF2EE)).strokeWidth(1)
                    settingsRow("关于应用", "版本 1.0.0 · 本地优先", "about")
                }.width(100.percent).backgroundColor(Color.White).borderRadius(18)
                Column(space: 10) {
                    Text("有效期规则").fontSize(16).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30)).width(100.percent)
                    Text("已过期：有效期早于今天。\n临期：今天至未来 7 天内到期。\n正常：超过 7 天后到期。")
                        .fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                    Text("以设备本地日期计算；打开应用或刷新时更新。请保持系统时间准确。")
                        .fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                }.width(100.percent).padding(16).backgroundColor(Color(0xEAF0DF)).borderRadius(18)
            }.width(100.percent).padding(left: 18, right: 18, top: 8, bottom: 28)
        }.scrollBar(BarState.Off)
    }

    @Builder
    func profileSettingsPage() {
        Scroll {
            Column(space: 16) {
                detailHeader("个人信息")
                Column(space: 16) {
                    Row {
                        avatarBadge(84.0)
                    }.width(100.percent).justifyContent(FlexAlign.Center)
                    Text("选择头像").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                    Row(space: 10) {
                        avatarChoice("🏡")
                        avatarChoice("😊")
                        avatarChoice("🌿")
                        avatarChoice("🩺")
                    }.width(100.percent)
                    Button(if (viewModel.avatarBusy) { "正在打开系统相册…" } else { "上传自定义头像" })
                        .width(100.percent).height(46).fontSize(14)
                        .backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B)).borderRadius(12)
                        .enabled(!viewModel.avatarBusy)
                        .onClick({ _ => viewModel.chooseProfilePhoto() })
                    Text("支持从系统相册选择一张图片作为头像，图片会保存在本机。")
                        .fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                    Text("昵称").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                    TextInput(text: viewModel.nickname, placeholder: "请输入昵称")
                        .height(48).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                        .onChange({ value: String => viewModel.nickname = value; viewModel.profileMessage = "" })
                    Text("性别").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                    Row(space: 8) {
                        genderChoice("男")
                        genderChoice("女")
                        genderChoice("其他")
                        genderChoice("保密")
                    }.width(100.percent)
                    Row(space: 12) {
                        Column(space: 6) {
                            Text("身高（cm）").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                            TextInput(text: viewModel.height, placeholder: "选填，例如 170")
                                .height(48).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                                .onChange({ value: String => viewModel.height = value; viewModel.profileMessage = "" })
                        }.layoutWeight(1)
                        Column(space: 6) {
                            Text("体重（kg）").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                            TextInput(text: viewModel.weight, placeholder: "选填，例如 65")
                                .height(48).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                                .onChange({ value: String => viewModel.weight = value; viewModel.profileMessage = "" })
                        }.layoutWeight(1)
                    }.width(100.percent)
                    Button("保存个人资料").width(100.percent).height(48).fontSize(16)
                        .backgroundColor(Color(0x176B55)).borderRadius(14)
                        .onClick({ _ => viewModel.saveProfile() })
                    if (viewModel.profileMessage != "") {
                        Text(viewModel.profileMessage).fontSize(13).fontColor(Color(0x24735B)).width(100.percent)
                    }
                    Text("这些信息只保存在本机，不会上传到云端。身高和体重为选填项。")
                        .fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                }.width(100.percent).padding(18).backgroundColor(Color.White).borderRadius(18)
            }.width(100.percent).padding(left: 18, right: 18, top: 8, bottom: 28)
        }.scrollBar(BarState.Off)
    }

    @Builder
    func privacySettingsPage() {
        Scroll {
            Column(space: 14) {
                detailHeader("隐私与权限")
                infoCard("本机数据", "药品记录和个人资料保存在本机应用沙箱。卸载应用或清除应用数据会删除记录。")
                infoCard("照片与识别", "药品识别使用已导入应用的照片。用户确认后，所选照片会经电脑端服务发送给 DeepSeek 识别文字；识别结果只用于填写表单，需要人工核对后才会保存。")
                infoCard("权限说明", "应用申请网络权限，仅用于访问电脑端识别服务。药品照片来自应用内已导入的图片，不申请持续的相机或相册读取权限；头像使用系统照片选择器按次选择。")
                infoCard("删除与留存", "不再需要记录时，可在清单中逐条移除。卸载应用或清除应用数据会同时删除药品记录、个人资料和已导入的照片。")
            }.width(100.percent).padding(left: 18, right: 18, top: 8, bottom: 28)
        }.scrollBar(BarState.Off)
    }

    @Builder
    func disclaimerSettingsPage() {
        Scroll {
            Column(space: 14) {
                detailHeader("免责声明")
                infoCard("非医疗建议", "本应用用于家庭药品有效期记录，不提供诊断、处方或用药建议。请以药品包装、说明书以及医生或药师的意见为准。")
                infoCard("识别可能出错", "OCR 可能误识别或漏识别药品名称和有效期。保存前请逐项对照实物；仅标注年月时，请核对具体日期。")
                infoCard("安全使用", "过期、变质或包装破损的药品请勿使用，并按当地要求处理。处方药请遵医嘱。")
            }.width(100.percent).padding(left: 18, right: 18, top: 8, bottom: 28)
        }.scrollBar(BarState.Off)
    }

    @Builder
    func aboutSettingsPage() {
        Scroll {
            Column(space: 14) {
                detailHeader("关于应用")
                infoCard("家庭医药箱", "一个本地优先的家庭药品有效期管理应用，帮助你登记药品、记录有效期并在临期或过期时及时检查。")
                infoCard("版本与技术", "版本 1.0.0\nHarmonyOS 6.0.2(22) · Cangjie 1.1.0 · ArkUI\n数据存储：ArkData 关系型数据库（本机 SQLite）")
                infoCard("网络与数据", "药品记录和个人资料保存在本机，不提供云同步或云端备份。药品识别需要电脑端服务联网，所选照片会发送给 DeepSeek；重要药品信息请另行留存。")
            }.width(100.percent).padding(left: 18, right: 18, top: 8, bottom: 28)
        }.scrollBar(BarState.Off)
    }

    @Builder
    func settingsPage() {
        if (viewModel.settingsDetail == "profile") {
            profileSettingsPage()
        } else if (viewModel.settingsDetail == "privacy") {
            privacySettingsPage()
        } else if (viewModel.settingsDetail == "disclaimer") {
            disclaimerSettingsPage()
        } else if (viewModel.settingsDetail == "about") {
            aboutSettingsPage()
        } else {
            settingsHomePage()
        }
    }

    func build() {
        Column {
            Row {
                Column(space: 4) {
                    Text("家庭医药箱").fontSize(23).fontWeight(FontWeight.Bold).fontColor(Color.White)
                    Text("HOME MEDICINE CABINET").fontSize(10).fontColor(Color(0xC6E2D5))
                }.alignItems(HorizontalAlign.Start)
            }.width(100.percent).padding(left: 20, right: 20, top: 14, bottom: 16)
                .backgroundColor(Color(0x176B55))
            if (viewModel.storageMessage != "") {
                Text(viewModel.storageMessage).fontSize(13).fontColor(Color(0xA94427))
                    .width(100.percent).padding(14).backgroundColor(Color(0xFFF0E9))
            }
            Tabs(barPosition: BarPosition.End, controller: tabsController, index: tabIndex) {
                TabContent { overviewPage() }.tabBar("概览")
                TabContent { listPage() }.tabBar("清单")
                TabContent { entryPage() }.tabBar("录入")
                TabContent { settingsPage() }.tabBar("设置")
            }.layoutWeight(1).onChange({ index: Int32 => tabIndex = index; viewModel.refreshItems() })
        }.width(100.percent).height(100.percent).backgroundColor(Color(0xF3F5EF))
    }
}
