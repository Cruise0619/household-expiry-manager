package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.view_models.*
import ohos_app_cangjie_entry.ioc.*

@Component
public class AboutPage {
    let infoPageViewModel: InfoPageViewModel = ServiceLocator.instance.infoPageViewModel

    @Builder
    func detailHeader(title: String) {
        Row(space: 12) {
            Button("‹ 返回").height(36).fontSize(13).backgroundColor(Color(0xE5EDE8))
                .fontColor(Color(0x38584B))
                .onClick({ _ => infoPageViewModel.goBack() })
            Text(title).fontSize(22).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30))
        }.width(100.percent)
    }

    func build() {
        Scroll {
            Column(space: 14) {
                detailHeader("关于应用")
                infoCard("家庭医药箱", "一个本地优先的家庭药品有效期管理应用，帮助你登记药品、记录有效期并在临期或过期时及时检查。")
                infoCard("版本与技术", "版本 1.0.0\nHarmonyOS 6.0.2(22) · Cangjie 1.1.0 · ArkUI\n数据存储：ArkData 关系型数据库（本机 SQLite）")
                infoCard("网络与数据", "药品记录和个人资料保存在本机，不提供云同步或云端备份。药品识别需要电脑端服务联网，所选照片会发送给 DeepSeek；重要药品信息请另行留存。")
            }.width(100.percent).padding(left: 18, right: 18, top: 8, bottom: 28)
        }.width(100.percent).height(100.percent).scrollBar(BarState.Off)
    }
}
