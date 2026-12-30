package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.view_models.*
import ohos_app_cangjie_entry.ioc.*

@Component
public class PrivacyPage {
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
                detailHeader("隐私与权限")
                infoCard("本机数据", "药品记录和个人资料保存在本机应用沙箱。卸载应用或清除应用数据会删除记录。")
                infoCard("照片与识别", "药品识别使用已导入应用的照片。用户确认后，所选照片会经电脑端服务发送给 DeepSeek 识别文字；识别结果只用于填写表单，需要人工核对后才会保存。")
                infoCard("权限说明", "应用申请网络权限，仅用于访问电脑端识别服务。在个人信息中选择“从系统相册选择头像”时，还会申请读取设备照片的权限，仅用于选取并复制头像，不会把系统相册中的照片上传。药品识别照片仍来自应用内已导入的图片；不申请相机权限。")
                infoCard("删除与留存", "不再需要记录时，可在清单中逐条移除。卸载应用或清除应用数据会同时删除药品记录、个人资料和已导入的照片。")
            }.width(100.percent).padding(left: 18, right: 18, top: 8, bottom: 28)
        }.width(100.percent).height(100.percent).scrollBar(BarState.Off)
    }
}
