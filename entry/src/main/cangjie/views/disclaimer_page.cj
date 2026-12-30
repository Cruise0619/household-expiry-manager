package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.view_models.*
import ohos_app_cangjie_entry.ioc.*

@Component
public class DisclaimerPage {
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
                detailHeader("免责声明")
                infoCard("非医疗建议", "本应用用于家庭药品有效期记录，不提供诊断、处方或用药建议。请以药品包装、说明书以及医生或药师的意见为准。")
                infoCard("识别可能出错", "OCR 可能误识别或漏识别药品名称和有效期。保存前请逐项对照实物；仅标注年月时，请核对具体日期。")
                infoCard("安全使用", "过期、变质或包装破损的药品请勿使用，并按当地要求处理。处方药请遵医嘱。")
            }.width(100.percent).padding(left: 18, right: 18, top: 8, bottom: 28)
        }.width(100.percent).height(100.percent).scrollBar(BarState.Off)
    }
}
