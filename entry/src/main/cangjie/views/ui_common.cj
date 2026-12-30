package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.models.*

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
func infoCard(title: String, content: String) {
    Column(space: 8) {
        Text(title).fontSize(16).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30))
        Text(content).fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
    }.width(100.percent).padding(16).backgroundColor(Color.White).borderRadius(18)
}
