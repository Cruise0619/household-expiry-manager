package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.models.*
import ohos_app_cangjie_common_library.view_models.*
import ohos_app_cangjie_entry.ioc.*

@Component
public class OverviewPage {
    @State var overviewViewModel: OverviewViewModel = ServiceLocator.instance.overviewViewModel

    func build() {
        Scroll {
            Column(space: 16) {
                Column(space: 12) {
                    Text("每一份安心，都有迹可循").fontSize(23).fontWeight(FontWeight.Bold).fontColor(Color.White)
                    Text("${overviewViewModel.todayText} · 家庭药品日常管理").fontSize(13).fontColor(Color(0xC6E2D5))
                    Row(space: 12) {
                        Column(space: 3) {
                            Text("${overviewViewModel.totalCount}").fontSize(36).fontWeight(FontWeight.Bold).fontColor(Color.White)
                            Text("已登记药品").fontSize(12).fontColor(Color(0xC6E2D5))
                        }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                        Column(space: 3) {
                            Text("${overviewViewModel.safeCount}").fontSize(36).fontWeight(FontWeight.Bold).fontColor(Color.White)
                            Text("有效期正常").fontSize(12).fontColor(Color(0xC6E2D5))
                        }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                    }.width(100.percent).margin(top: 4)
                    Button("＋ 登记一份药品").height(48).width(100.percent)
                        .fontSize(16).fontColor(Color(0x163C30)).backgroundColor(Color(0xE3F2BD))
                        .onClick({ _ => overviewViewModel.openNewEntry() })
                }.width(100.percent).alignItems(HorizontalAlign.Start).padding(22)
                    .backgroundColor(Color(0x176B55)).borderRadius(22)
                Row(space: 12) {
                    Column(space: 6) {
                        Text("${overviewViewModel.expiredCount}").fontSize(28).fontWeight(FontWeight.Bold).fontColor(Color(0xA94427))
                        Text("已经过期").fontSize(13).fontColor(Color(0x815347))
                    }.layoutWeight(1).padding(18).backgroundColor(Color(0xFFF0E9)).borderRadius(18)
                    Column(space: 6) {
                        Text("${overviewViewModel.expiringCount}").fontSize(28).fontWeight(FontWeight.Bold).fontColor(Color(0x8B651D))
                        Text("7 天内到期").fontSize(13).fontColor(Color(0x796946))
                    }.layoutWeight(1).padding(18).backgroundColor(Color(0xFAF2DA)).borderRadius(18)
                }.width(100.percent)
                Column(space: 12) {
                    Row {
                        Text("需要关注").fontSize(18).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30))
                        Blank()
                        Text("最早到期优先").fontSize(12).fontColor(Color(0x61766B))
                    }.width(100.percent)
                    if (overviewViewModel.totalCount == 0) {
                        Text("医药箱还是空的").fontSize(17).fontWeight(FontWeight.Medium).fontColor(Color(0x38584B)).margin(top: 16)
                        Text("从家里常备的一盒药开始，登记名称与有效期。")
                            .fontSize(14).fontColor(Color(0x61766B)).margin(bottom: 16)
                    } else if (overviewViewModel.urgentCount == 0) {
                        Text("已登记药品暂无临期或过期").fontSize(16).fontColor(Color(0x24735B)).margin(top: 12)
                        Text("也请定期检查包装、储存条件及开封后的使用期限。")
                            .fontSize(13).fontColor(Color(0x61766B)).margin(bottom: 12)
                    } else {
                        ForEach(overviewViewModel.items, itemGeneratorFunc: { item: HouseholdItem, index: Int64 =>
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
                                        .onClick({ _ => overviewViewModel.editItem(item.id) })
                                }.width(100.percent).alignItems(HorizontalAlign.Start).padding(12)
                                    .backgroundColor(Color(0xF6F8F4)).borderRadius(12)
                            }
                        })
                    }
                    if (overviewViewModel.invalidDateCount > 0) {
                        Text("有 ${overviewViewModel.invalidDateCount} 份药品的日期需要补全或修正。")
                            .fontSize(13).fontColor(Color(0xA94427))
                    }
                }.width(100.percent).padding(18).backgroundColor(Color.White).borderRadius(18)
                Text("有效期提醒不代表用药建议。过期药品请停止使用，处方药请遵医嘱。")
                    .fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
            }.width(100.percent).padding(left: 18, right: 18, top: 8, bottom: 28)
        }.scrollBar(BarState.Off)
    }
}
