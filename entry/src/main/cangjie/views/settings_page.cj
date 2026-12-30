package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.models.*
import ohos_app_cangjie_common_library.view_models.*
import ohos_app_cangjie_entry.ioc.*

@Component
public class SettingsPage {
    @State var settingsViewModel: SettingsViewModel = ServiceLocator.instance.settingsViewModel
    @State var profileViewModel: ProfileViewModel = ServiceLocator.instance.profileViewModel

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
                if (action == "refresh") { settingsViewModel.refreshData() } else { settingsViewModel.openSettingsDetail(action) }
            })
    }

    @Builder
    func avatarBadge(size: Float64) {
        if (profileViewModel.hasCustomAvatar()) {
            Image(profileViewModel.avatarSymbol).width(size).height(size)
                .objectFit(ImageFit.Cover).borderRadius(size / 2.0)
        } else {
            Row {
                Text(profileViewModel.avatarSymbol).fontSize(size / 2.0)
            }.width(size).height(size).justifyContent(FlexAlign.Center)
                .backgroundColor(Color(0xEAF0DF)).borderRadius(size / 2.0)
        }
    }

    func build() {
        Scroll {
            Column(space: 16) {
                sectionHeading("设置", "管理个人资料、隐私和本机数据")
                Row(space: 12) {
                    avatarBadge(64.0)
                    Column(space: 4) {
                        Text(profileViewModel.nickname).fontSize(18).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30))
                        Text(profileViewModel.profileSummary()).fontSize(12).fontColor(Color(0x61766B))
                    }.alignItems(HorizontalAlign.Start).layoutWeight(1)
                    Text("›").fontSize(24).fontColor(Color(0xA9B5AF))
                }.width(100.percent).padding(16).backgroundColor(Color.White).borderRadius(18)
                    .onClick({ _ => settingsViewModel.openSettingsDetail("profile") })
                Column(space: 0) {
                    settingsRow("刷新数据",
                        if (settingsViewModel.refreshMessage != "") { settingsViewModel.refreshMessage } else { "重新读取本机数据并更新有效期状态" },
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
}
