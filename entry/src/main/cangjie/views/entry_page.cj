package ohos_app_cangjie_entry.views

import std.time.DateTime
import std.time.Month
import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.view_models.*
import ohos_app_cangjie_entry.ioc.*

@Component
public class EntryPage {
    @State var entryViewModel: EntryViewModel = ServiceLocator.instance.entryViewModel
    @State var datePickerOpen: Bool = false

    func build() {
        Scroll {
            Column(space: 14) {
                sectionHeading(if (entryViewModel.editingId >= 0) { "更新药品信息" } else { "登记一份安心" }, "选择药盒照片辅助填写，或直接手动录入")
                if (entryViewModel.editingId >= 0) {
                    Button("取消编辑 · 新建登记").height(40).backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B))
                        .onClick({ _ => entryViewModel.cancelEdit() })
                }
                Column(space: 12) {
                    Text("01  选择药盒照片").fontSize(17).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30)).width(100.percent)
                    Text("拍清药品名称与有效期，避免反光。它们通常在药盒不同侧面，可多选同一盒药品的照片分别识别。")
                        .fontSize(13).fontColor(Color(0x61766B)).width(100.percent)
                    Row(space: 10) {
                        Button(if (entryViewModel.captureBusy) { "处理中…" } else { "选照片识别" })
                            .height(48).layoutWeight(1).fontSize(15).backgroundColor(Color(0x176B55))
                            .enabled(!entryViewModel.captureBusy)
                            .onClick({ _ => entryViewModel.recognizeMedicinePhoto() })
                        Button("本地照片").height(48).layoutWeight(1).fontSize(15)
                            .backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B))
                            .enabled(!entryViewModel.captureBusy)
                            .onClick({ _ => entryViewModel.chooseMedicinePhoto() })
                    }.width(100.percent)
                    Text(entryViewModel.photoState).fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
                    if (entryViewModel.recognitionPhotoUris.size > 0) {
                        Text("本次识别照片（${entryViewModel.recognitionPhotoUris.size} 张）")
                            .fontSize(13).fontWeight(FontWeight.Bold).fontColor(Color(0x38584B)).width(100.percent)
                        ForEach(entryViewModel.recognitionPhotoUris, itemGenerator: { uri: String, index: Int64 =>
                            Column(space: 6) {
                                Text("照片 ${index + 1}").fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                                Image(uri).width(100.percent).height(160).objectFit(ImageFit.Contain).borderRadius(12)
                            }
                        })
                    } else if (entryViewModel.photoUri != "") {
                        Image(entryViewModel.photoUri).width(100.percent).height(180).objectFit(ImageFit.Contain).borderRadius(12)
                    }
                    if (entryViewModel.recognitionWarning != "") {
                        Text(entryViewModel.recognitionWarning).fontSize(13).fontColor(Color(0xA94427)).width(100.percent)
                    }
                    if (entryViewModel.recognitionText != "") {
                        Text("识别原文 · 请对照药盒核查").fontSize(13).fontWeight(FontWeight.Bold).fontColor(Color(0x38584B)).width(100.percent)
                        Text(entryViewModel.recognitionText).fontSize(13).fontColor(Color(0x61766B)).width(100.percent)
                    }
                }.width(100.percent).padding(18).backgroundColor(Color.White).borderRadius(18)
                Column(space: 12) {
                    Text("02  核对并补全信息").fontSize(17).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30)).width(100.percent)
                    Text("药品名称 *").fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
                    TextInput(text: entryViewModel.itemName, placeholder: "按药盒填写完整名称")
                        .height(48).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                        .onChange({ value: String => entryViewModel.itemName = value; entryViewModel.confirmRecognition(false) })
                    Text("药品分类 *").fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
                    TextPicker(range: entryViewModel.formCategoryOptions(), selected: entryViewModel.categoryIndex())
                        .height(150).width(100.percent).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                        .onChange({ value: String, _: UInt32 => entryViewModel.chooseFormCategory(value) })
                    Text("生产日期（选填）").fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
                    TextInput(text: entryViewModel.productionDate, placeholder: "例如 2026-08-31；未标注可留空")
                        .height(48).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                        .onChange({ value: String => entryViewModel.productionDate = value; entryViewModel.confirmRecognition(false) })
                    Text("有效期至 *").fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
                    TextInput(text: entryViewModel.expiryDate, placeholder: "请填写有效期，如 2027-08-31")
                        .height(48).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                        .onChange({ value: String => entryViewModel.enterExpiryDate(value) })
                    Button(if (datePickerOpen) { "收起日期选择器" } else { "滚动选择日期" })
                        .height(40).fontSize(13).backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B))
                        .onClick({ _ => datePickerOpen = !datePickerOpen })
                    if (datePickerOpen) {
                    DatePicker(
                        start: DateTime.of(year: 2000, month: Month.of(1), dayOfMonth: 1),
                        end: DateTime.of(year: 2100, month: Month.of(12), dayOfMonth: 31),
                        selected: entryViewModel.expiryDateTime()
                    ).lunar(false).height(170).width(100.percent).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                        .onDateChange({ value => entryViewModel.chooseExpiryDate(value.year, value.month.toInteger(), value.dayOfMonth) })
                    }
                    Text("上下滑动选择有效期，不要误填生产日期。仅标注年月时，请先核对包装说明；状态会根据日期自动计算。")
                        .fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                    Text("数量与单位 *").fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
                    Row(space: 10) {
                        Column(space: 4) {
                            Text("数量").fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                            TextInput(text: entryViewModel.quantityAmount, placeholder: "例如 7 或 0.5")
                                .height(48).width(100.percent).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                                .onChange({ value: String => entryViewModel.chooseQuantityAmount(value) })
                        }.layoutWeight(1)
                        Column(space: 4) {
                            Text("单位").fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                            TextPicker(range: entryViewModel.unitOptions, selected: entryViewModel.unitIndex())
                                .height(150).width(100.percent).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                                .onChange({ value: String, _: UInt32 => entryViewModel.chooseQuantityUnit(value) })
                        }.layoutWeight(1)
                    }.width(100.percent)
                }.width(100.percent).padding(18).backgroundColor(Color.White).borderRadius(18)
                if (entryViewModel.hasRecognitionDraft) {
                    Column(space: 10) {
                        Text("识别可能出错，保存前必须人工核对名称和有效期。")
                            .fontSize(13).fontColor(Color(0x815347)).width(100.percent)
                        Button(if (entryViewModel.recognitionConfirmed) { "✓ 已对照实物核对 · 点击取消" } else { "我已对照药盒，确认信息无误" })
                            .height(46).width(100.percent).fontSize(13)
                            .backgroundColor(choiceColor(entryViewModel.recognitionConfirmed))
                            .fontColor(choiceText(entryViewModel.recognitionConfirmed))
                            .onClick({ _ => entryViewModel.confirmRecognition(!entryViewModel.recognitionConfirmed) })
                    }.width(100.percent).padding(16).backgroundColor(Color(0xFFF0E9)).borderRadius(16)
                }
                if (entryViewModel.saveMessage != "") {
                    Text(entryViewModel.saveMessage).fontSize(14).fontColor(Color(0x38584B)).width(100.percent)
                        .padding(14).backgroundColor(Color(0xE5EDE8)).borderRadius(12)
                }
                Button(if (entryViewModel.editingId >= 0) { "保存修改" } else { "加入家庭医药箱" })
                    .width(100.percent).height(52).fontSize(17).backgroundColor(Color(0x176B55)).borderRadius(14)
                    .enabled(!entryViewModel.isBusy && !entryViewModel.captureBusy && (!entryViewModel.hasRecognitionDraft || entryViewModel.recognitionConfirmed))
                    .onClick({ _ => entryViewModel.saveItem() })
                Text("照片识别仅辅助录入，不用于判断药品真伪、适应症或服用剂量。")
                    .fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
            }.width(100.percent).padding(left: 18, right: 18, top: 8, bottom: 30)
        }.scrollBar(BarState.Off)
    }
}
