package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.navigation.*
import ohos_app_cangjie_common_library.view_models.*
import ohos_app_cangjie_entry.ioc.*

@Entry
@Component
public class EntryView {
    @State var mainViewModel: MainViewModel = ServiceLocator.instance.mainViewModel
    @State var inventoryViewModel: InventoryViewModel = ServiceLocator.instance.inventoryViewModel
    @State var overviewRoute: String = MenuRoutes.overview
    @State var inventoryRoute: String = MenuRoutes.inventory
    @State var entryRoute: String = MenuRoutes.entry
    @State var settingsRoute: String = MenuRoutes.settings
    let tabsController: TabsController = TabsController()

    protected override func aboutToAppear(): Unit {
        let locator = ServiceLocator.instance
        locator.overviewViewModel.refreshItems()
        locator.inventoryViewModel.refreshItems()
    }

    protected override func onPageShow(): Unit {
        let locator = ServiceLocator.instance
        locator.overviewViewModel.refreshItems()
        locator.inventoryViewModel.refreshItems()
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
            if (inventoryViewModel.storageMessage != "") {
                Text(inventoryViewModel.storageMessage).fontSize(13).fontColor(Color(0xA94427))
                    .width(100.percent).padding(14).backgroundColor(Color(0xFFF0E9))
            }
            if (mainViewModel.currentContentRoute != "") {
                Column {
                    // Keyed remount: the route @Prop of an already mounted
                    // ViewLocator is not re-read by this ArkUI version, so key
                    // the content host by the current route.
                    ForEach([mainViewModel.currentContentRoute],
                        itemGenerator: { route: String, _: Int64 => ViewLocator(route: route) },
                        keyGenerator: { route: String, _: Int64 => route })
                }.layoutWeight(1).width(100.percent)
            } else {
                Tabs(barPosition: BarPosition.End, controller: tabsController, index: mainViewModel.menuIndex) {
                    TabContent { ViewLocator(route: overviewRoute) }.tabBar("概览")
                    TabContent { ViewLocator(route: inventoryRoute) }.tabBar("清单")
                    TabContent { ViewLocator(route: entryRoute) }.tabBar("录入")
                    TabContent { ViewLocator(route: settingsRoute) }.tabBar("设置")
                }.layoutWeight(1).onChange({ index: Int32 => mainViewModel.requestMenu(index) })
            }
        }.width(100.percent).height(100.percent).backgroundColor(Color(0xF3F5EF))
    }
}
