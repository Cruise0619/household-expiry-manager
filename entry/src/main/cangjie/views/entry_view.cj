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
    @State
    var viewModel: HomeViewModel = HomeViewModel()

    func build() {
        Column {
            Row {
                Column {
                    Text("家庭医药箱")
                        .fontSize(26)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(Color(0x173D35))
                    Text("拍一下药盒，安心管理每一份家庭用药")
                        .fontSize(13)
                        .fontColor(Color(0x71817C))
                        .margin(top: 4)
                }.alignItems(HorizontalAlign.Start)
            }.width(100.percent).padding(left: 20, right: 20, top: 18, bottom: 12)

            Tabs(barPosition: BarPosition.End) {
                TabContent {
                    Scroll {
                        Column(space: 14) {
                            Row(space: 10) {
                                Column {
                                    Text("${viewModel.totalCount}").fontSize(30).fontWeight(FontWeight.Bold).fontColor(Color(0x173D35))
                                    Text("登记药品").fontSize(12).fontColor(Color(0x71817C))
                                }.layoutWeight(1).padding(16).backgroundColor(Color.White).borderRadius(16)
                                Column {
                                    Text("${viewModel.urgentCount}").fontSize(30).fontWeight(FontWeight.Bold).fontColor(Color(0xE15D44))
                                    Text("需优先处理").fontSize(12).fontColor(Color(0x71817C))
                                }.layoutWeight(1).padding(16).backgroundColor(Color.White).borderRadius(16)
                            }
                            Column {
                                Row {
                                    Text("优先处理").fontSize(19).fontWeight(FontWeight.Bold).fontColor(Color(0x173D35))
                                    Blank()
                                    Text("按到期日排序").fontSize(12).fontColor(Color(0x24A889))
                                }.width(100.percent).margin(bottom: 12)
                                ForEach(viewModel.items, itemGeneratorFunc: { item: HouseholdItem, _: Int64 =>
                                    Row {
                                        Column {
                                            Text(item.name).fontSize(16).fontWeight(FontWeight.Medium).fontColor(Color(0x173D35))
                                            Text("${item.category} · ${item.quantity} · ${item.expiryDate}")
                                                .fontSize(12).fontColor(Color(0x71817C)).margin(top: 5)
                                        }.alignItems(HorizontalAlign.Start)
                                        Blank()
                                        Text(item.status).fontSize(12).fontColor(Color(0xD66A32))
                                    }.width(100.percent).padding(top: 12, bottom: 12)
                                })
                            }.padding(16).backgroundColor(Color.White).borderRadius(16)
                            Column {
                                Text("用药安全提示").fontSize(16).fontWeight(FontWeight.Bold).fontColor(Color(0x173D35))
                                Text("过期药品请停止使用，并按照当地药品回收要求妥善处理。")
                                    .fontSize(13).fontColor(Color(0x52655F)).margin(top: 8)
                            }.width(100.percent).alignItems(HorizontalAlign.Start).padding(16)
                                .backgroundColor(Color(0xE8F7F2)).borderRadius(16)
                        }.width(100.percent).padding(left: 16, right: 16, top: 8, bottom: 24)
                    }.scrollBar(BarState.Off)
                }.tabBar("概览")

                TabContent {
                    Column {
                        Text("家庭药品清单").fontSize(22).fontWeight(FontWeight.Bold).fontColor(Color(0x173D35))
                            .width(100.percent).margin(bottom: 12)
                        Row(space: 8) {
                            Button("全部").layoutWeight(1).backgroundColor(Color(0x24A889))
                                .onClick({ _ => viewModel.chooseCategory("全部") })
                            Button("感冒用药").layoutWeight(1).backgroundColor(Color(0x8BA9A0))
                                .onClick({ _ => viewModel.chooseCategory("感冒用药") })
                            Button("外用药").layoutWeight(1).backgroundColor(Color(0x8BA9A0))
                                .onClick({ _ => viewModel.chooseCategory("外用药") })
                        }.margin(bottom: 12)
                        List(space: 10) {
                            ForEach(viewModel.items, itemGeneratorFunc: { item: HouseholdItem, index: Int64 =>
                                if (viewModel.selectedCategory == "全部" || viewModel.selectedCategory == item.category) {
                                    ListItem {
                                        Column {
                                            Row {
                                                Text(item.name).fontSize(17).fontWeight(FontWeight.Bold).fontColor(Color(0x173D35))
                                                Blank()
                                                Text(item.status).fontSize(12).fontColor(Color(0xD66A32))
                                            }.width(100.percent)
                                            Row {
                                                Text("${item.category}　${item.quantity}　到期 ${item.expiryDate}")
                                                    .fontSize(13).fontColor(Color(0x71817C)).layoutWeight(1)
                                                Button("移除").fontSize(11).height(32).backgroundColor(Color(0xDDEAE6))
                                                    .fontColor(Color(0x52655F)).onClick({ _ => viewModel.deleteItem(index) })
                                            }.width(100.percent).margin(top: 8)
                                        }.padding(16).backgroundColor(Color.White).borderRadius(16)
                                    }
                                }
                            })
                        }.layoutWeight(1).scrollBar(BarState.Off)
                    }.width(100.percent).height(100.percent).padding(16)
                }.tabBar("清单")

                TabContent {
                    Scroll {
                        Column(space: 14) {
                            Text("拍照录入药品").fontSize(22).fontWeight(FontWeight.Bold).fontColor(Color(0x173D35)).width(100.percent)
                            Text("请将药品名称、规格和有效期完整放入取景框").fontSize(13).fontColor(Color(0x71817C)).width(100.percent)
                            Column(space: 10) {
                                Text("📷").fontSize(48)
                                Text(viewModel.photoState).fontSize(14).fontColor(Color(0x52655F))
                                Button("拍照识别药盒")
                                    .width(100.percent).height(48).fontSize(16)
                                    .backgroundColor(Color(0x24A889)).borderRadius(14)
                                    .onClick({ _ => viewModel.recognizeMedicinePhoto() })
                            }.width(100.percent).padding(22).backgroundColor(Color.White).borderRadius(18)
                            if (viewModel.photoReady) {
                                Text("识别结果 · 保存前可修正").fontSize(16).fontWeight(FontWeight.Bold).fontColor(Color(0x173D35)).width(100.percent)
                            }
                            Text("药品名称").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                            TextInput(text: viewModel.itemName, placeholder: "拍照后自动识别")
                                .height(48).backgroundColor(Color.White).borderRadius(12)
                                .onChange({ value: String => viewModel.itemName = value })
                            Text("药品分类").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                            Row(space: 8) {
                                Button("感冒用药").layoutWeight(1).backgroundColor(Color(0x24A889))
                                    .onClick({ _ => viewModel.category = "感冒用药" })
                                Button("退烧止痛").layoutWeight(1).backgroundColor(Color(0xAAB8B3))
                                    .onClick({ _ => viewModel.category = "退烧止痛" })
                                Button("外用药").layoutWeight(1).backgroundColor(Color(0xAAB8B3))
                                    .onClick({ _ => viewModel.category = "外用药" })
                            }
                            Text("到期日期 · ${viewModel.expiryDate}").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                            DatePicker(
                                start: DateTime.of(year: 2026, month: Month.of(1), dayOfMonth: 1),
                                end: DateTime.of(year: 2036, month: Month.of(12), dayOfMonth: 31),
                                selected: DateTime.of(year: 2026, month: Month.of(10), dayOfMonth: 27)
                            ).onDateChange({ value =>
                                viewModel.expiryDate = value.year.toString() + "-" + value.month.toString() + "-" + value.dayOfMonth.toString()
                            }).height(150).backgroundColor(Color.White).borderRadius(14)
                            Text("识别状态修正").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                            Row(space: 8) {
                                Button("已过期").layoutWeight(1).backgroundColor(Color(0xD66A32))
                                    .onClick({ _ => viewModel.expiryStatus = "已过期" })
                                Button("7天内").layoutWeight(1).backgroundColor(Color(0xE9953E))
                                    .onClick({ _ => viewModel.expiryStatus = "7 天后到期" })
                                Button("正常").layoutWeight(1).backgroundColor(Color(0x24A889))
                                    .onClick({ _ => viewModel.expiryStatus = "状态良好" })
                            }
                            Text("规格与数量").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                            TextInput(text: viewModel.quantity, placeholder: "例如：2 盒")
                                .height(48).backgroundColor(Color.White).borderRadius(12)
                                .onChange({ value: String => viewModel.quantity = value })
                            Button("确认加入医药箱")
                                .width(100.percent).height(50).fontSize(16).backgroundColor(Color(0x24A889)).borderRadius(14)
                                .onClick({ _ => viewModel.saveItem() })
                            if (viewModel.saveMessage != "") {
                                Text(viewModel.saveMessage).fontSize(14).fontColor(Color(0x24A889)).width(100.percent)
                            }
                        }.width(100.percent).padding(18)
                    }.scrollBar(BarState.Off)
                }.tabBar("添加")

                TabContent {
                    Scroll {
                        Column(space: 14) {
                            Text("家庭用药概览").fontSize(22).fontWeight(FontWeight.Bold).fontColor(Color(0x173D35)).width(100.percent)
                            Column {
                                Text("${viewModel.totalCount}").fontSize(42).fontWeight(FontWeight.Bold).fontColor(Color(0x24A889))
                                Text("当前登记药品").fontSize(13).fontColor(Color(0x71817C))
                            }.width(100.percent).padding(22).backgroundColor(Color.White).borderRadius(18)
                            Row(space: 10) {
                                Column { Text("${viewModel.medicineCount}").fontSize(28).fontWeight(FontWeight.Bold); Text("药品总数") }.layoutWeight(1).padding(16).backgroundColor(Color(0xE8F7F2)).borderRadius(16)
                                Column { Text("${viewModel.urgentCount}").fontSize(28).fontWeight(FontWeight.Bold); Text("临期/过期") }.layoutWeight(1).padding(16).backgroundColor(Color(0xFFF2E6)).borderRadius(16)
                                Column { Text("${viewModel.safeCount}").fontSize(28).fontWeight(FontWeight.Bold); Text("状态良好") }.layoutWeight(1).padding(16).backgroundColor(Color(0xEEF1FF)).borderRadius(16)
                            }
                            Column {
                                Text("管理建议").fontSize(17).fontWeight(FontWeight.Bold).fontColor(Color(0x173D35)).width(100.percent)
                                Text("定期检查家庭药品有效期；处方药请遵医嘱使用，过期药品不要继续服用。")
                                    .fontSize(14).fontColor(Color(0x52655F)).width(100.percent).margin(top: 10)
                            }.padding(18).backgroundColor(Color.White).borderRadius(16)
                        }.padding(18).width(100.percent)
                    }.scrollBar(BarState.Off)
                }.tabBar("统计")

                TabContent {
                    Scroll {
                    Column(space: 12) {
                        Text("设置与说明").fontSize(22).fontWeight(FontWeight.Bold).fontColor(Color(0x173D35)).width(100.percent)
                        Column(space: 12) {
                            Text(viewModel.avatarSymbol).fontSize(58)
                            Text("选择 / 上传头像").fontSize(14).fontWeight(FontWeight.Bold).fontColor(Color(0x173D35))
                            Row(space: 10) {
                                Button("🏡").layoutWeight(1).backgroundColor(Color(0xE8F7F2))
                                    .onClick({ _ => viewModel.uploadAvatar("🏡") })
                                Button("😊").layoutWeight(1).backgroundColor(Color(0xFFF2E6))
                                    .onClick({ _ => viewModel.uploadAvatar("😊") })
                                Button("🌿").layoutWeight(1).backgroundColor(Color(0xEEF1FF))
                                    .onClick({ _ => viewModel.uploadAvatar("🌿") })
                            }.width(100.percent)
                            Text("昵称").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                            TextInput(text: viewModel.nickname, placeholder: "请输入昵称")
                                .height(46).backgroundColor(Color(0xF4F8F6)).borderRadius(12)
                                .onChange({ value: String => viewModel.nickname = value })
                            Text("性别").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                            Row(space: 8) {
                                Button("男").layoutWeight(1).backgroundColor(Color(0x8BA9A0))
                                    .onClick({ _ => viewModel.chooseGender("男") })
                                Button("女").layoutWeight(1).backgroundColor(Color(0x8BA9A0))
                                    .onClick({ _ => viewModel.chooseGender("女") })
                                Button("保密").layoutWeight(1).backgroundColor(Color(0x24A889))
                                    .onClick({ _ => viewModel.chooseGender("保密") })
                            }
                            Text("当前选择：${viewModel.gender}").fontSize(12).fontColor(Color(0x71817C)).width(100.percent)
                            Button("保存个人资料").width(100.percent).height(46).backgroundColor(Color(0x24A889))
                                .onClick({ _ => viewModel.saveProfile() })
                            if (viewModel.profileMessage != "") {
                                Text(viewModel.profileMessage).fontSize(13).fontColor(Color(0x24A889)).width(100.percent)
                            }
                        }.padding(18).backgroundColor(Color.White).borderRadius(18)
                        Column {
                            Text("到期提醒").fontSize(17).fontWeight(FontWeight.Bold).width(100.percent)
                            Text("默认提前 7 天提醒，重要药品建议额外人工复核。")
                                .fontSize(13).fontColor(Color(0x71817C)).width(100.percent).margin(top: 8)
                        }.padding(18).backgroundColor(Color.White).borderRadius(16)
                        Column {
                            Text("数据与隐私").fontSize(17).fontWeight(FontWeight.Bold).width(100.percent)
                            Text("药品数据保存在本机 SQLite 数据库中，卸载应用后会被清除；不上传药品照片或家庭用药信息。")
                                .fontSize(13).fontColor(Color(0x71817C)).width(100.percent).margin(top: 8)
                        }.padding(18).backgroundColor(Color.White).borderRadius(16)
                        Column {
                            Text("关于项目").fontSize(17).fontWeight(FontWeight.Bold).width(100.percent)
                            Text("家庭医药箱 · 家庭药品保质期管理")
                                .fontSize(13).fontColor(Color(0x71817C)).width(100.percent).margin(top: 8)
                        }.padding(18).backgroundColor(Color.White).borderRadius(16)
                    }.width(100.percent).padding(18)
                    }.scrollBar(BarState.Off)
                }.tabBar("我的")
            }.layoutWeight(1)
        }.width(100.percent).height(100.percent).backgroundColor(Color(0xF4F8F6))
    }
}
