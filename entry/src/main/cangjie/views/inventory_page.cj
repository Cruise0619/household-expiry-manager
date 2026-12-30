package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.models.*
import ohos_app_cangjie_common_library.view_models.*
import ohos_app_cangjie_entry.ioc.*

@Component
public class InventoryPage {
    @State var inventoryViewModel: InventoryViewModel = ServiceLocator.instance.inventoryViewModel
    @Builder
    func categoryChoice(label: String) {
        Button(label).fontSize(12).height(40).layoutWeight(1)
            .backgroundColor(choiceColor(inventoryViewModel.selectedCategory == label))
            .fontColor(choiceText(inventoryViewModel.selectedCategory == label))
            .onClick({ _ => inventoryViewModel.chooseCategory(label) })
    }

    @Builder
    func statusChoice(label: String) {
        Button(label).fontSize(13).height(40).layoutWeight(1)
            .backgroundColor(choiceColor(inventoryViewModel.selectedStatus == label))
            .fontColor(choiceText(inventoryViewModel.selectedStatus == label))
            .onClick({ _ => inventoryViewModel.chooseStatus(label) })
    }

    func build() {
        Column(space: 12) {
            sectionHeading("家里的药，都在这里", "搜索、筛选并核对每份药品的有效期")
            TextInput(text: inventoryViewModel.searchText, placeholder: "搜索药品名称、分类")
                .height(48).backgroundColor(Color.White).borderRadius(14)
                .onChange({ value: String => inventoryViewModel.search(value) })
            Row(space: 6) {
                categoryChoice("全部")
                categoryChoice("感冒用药")
                categoryChoice("退烧止痛")
            }.width(100.percent)
            Row(space: 6) {
                categoryChoice("外用药")
                categoryChoice("医疗用品")
                categoryChoice("其他药品")
            }.width(100.percent)
            Row(space: 6) {
                statusChoice("全部")
                statusChoice("需处理")
                statusChoice("正常")
            }.width(100.percent)
            Row {
                Text("找到 ${inventoryViewModel.filteredCount} 份药品").fontSize(12).fontColor(Color(0x61766B))
                Blank()
                Button("刷新").height(36).fontSize(12).backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B))
                    .onClick({ _ => inventoryViewModel.refreshItems() })
            }.width(100.percent)
            if (inventoryViewModel.inventoryMessage != "") {
                Text(inventoryViewModel.inventoryMessage).fontSize(13).fontColor(Color(0x38584B)).width(100.percent)
            }
            if (inventoryViewModel.filteredCount == 0) {
                Column(space: 10) {
                    Text("暂无符合条件的药品").fontSize(18).fontWeight(FontWeight.Medium).fontColor(Color(0x38584B))
                    Text("试试其他关键词或分类，也可以登记新的药品。")
                        .fontSize(13).fontColor(Color(0x61766B))
                    Button("登记药品").height(44).backgroundColor(Color(0x176B55))
                        .onClick({ _ => inventoryViewModel.openNewEntry() })
                }.width(100.percent).padding(22).backgroundColor(Color.White).borderRadius(18)
            }
            List(space: 12) {
                ForEach(inventoryViewModel.items, itemGeneratorFunc: { item: HouseholdItem, index: Int64 =>
                    if (inventoryViewModel.matchesFilter(item)) {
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
                                if (inventoryViewModel.pendingDeleteId == item.id) {
                                    Text("确认移除这份药品？移除后无法撤销。")
                                        .fontSize(13).fontColor(Color(0xA94427)).width(100.percent)
                                    Row(space: 10) {
                                        Button("取消").height(40).layoutWeight(1).backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B))
                                            .onClick({ _ => inventoryViewModel.cancelDelete() })
                                        Button("确认移除").height(40).layoutWeight(1).backgroundColor(Color(0xA94427))
                                            .onClick({ _ => inventoryViewModel.confirmDelete() })
                                    }.width(100.percent)
                                } else {
                                    Row(space: 10) {
                                        Button("编辑信息").height(40).layoutWeight(1).backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B))
                                            .onClick({ _ => inventoryViewModel.editItem(index) })
                                        Button("移除").height(40).backgroundColor(Color(0xFFF0E9)).fontColor(Color(0xA94427))
                                            .onClick({ _ => inventoryViewModel.requestDelete(index) })
                                    }.width(100.percent)
                                }
                            }.width(100.percent).padding(18).backgroundColor(Color.White).borderRadius(18)
                        }
                    }
                })
            }.layoutWeight(1).scrollBar(BarState.Off)
        }.width(100.percent).height(100.percent).padding(left: 18, right: 18, top: 8, bottom: 16)
    }
}
