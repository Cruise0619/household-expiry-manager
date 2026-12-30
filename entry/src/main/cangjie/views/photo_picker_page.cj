package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.models.*
import ohos_app_cangjie_common_library.view_models.*
import ohos_app_cangjie_entry.ioc.*

@Component
public class PhotoPickerPage {
    @State var photoPickerViewModel: PhotoPickerViewModel = ServiceLocator.instance.photoPickerViewModel

    func build() {
        Scroll {
            Column(space: 16) {
                sectionHeading(
                    if (photoPickerViewModel.avatarMode) { "选择头像照片" } else { "选择同一盒药品的照片" },
                    if (photoPickerViewModel.avatarMode) { "从本机已导入的照片中选择一张" } else { "可多选，逐张识别后合并药名和日期" }
                )
                Row(space: 12) {
                    Button(if (photoPickerViewModel.avatarMode) { "返回个人资料" } else { "返回录入" })
                        .onClick({ _ => photoPickerViewModel.goBack() })
                    Button("刷新照片").onClick({ _ => photoPickerViewModel.refreshPhotos() })
                }
                Text("这是已导入应用的本地照片，不是系统相册。电脑新增照片需先导入模拟器。")
                    .fontSize(13).fontColor(Color(0x61766B)).width(100.percent)
                if (!photoPickerViewModel.avatarMode) {
                    Text("多张照片会被当作同一盒药品的不同侧面，请勿混选不同药品。")
                        .fontSize(13).fontColor(Color(0xA94427)).width(100.percent)
                }
                if (photoPickerViewModel.localPhotoMessage != "") {
                    Text(photoPickerViewModel.localPhotoMessage).fontSize(14).fontColor(Color(0xA94427))
                }
                if (photoPickerViewModel.localPhotos.size == 0) {
                    Text("暂无照片，请先导入 JPG 或 PNG 图片，再点击刷新照片。")
                        .fontSize(16).padding(24)
                }
                ForEach(photoPickerViewModel.localPhotos, itemGenerator: { uri: String, index: Int64 =>
                    Column(space: 8) {
                        Image(uri).width(100.percent).height(170).objectFit(ImageFit.Contain)
                        Button(if (photoPickerViewModel.selectedLocalPhotos.contains(uri)) { "已选中照片 ${index + 1}" } else { "选择照片 ${index + 1}" })
                            .backgroundColor(Color(0x176B55)).fontColor(Color.White)
                            .onClick({ _ => photoPickerViewModel.toggle(uri) })
                    }.width(100.percent).padding(12).backgroundColor(Color.White).borderRadius(16)
                })
                if (photoPickerViewModel.selectedLocalPhotos.size > 0) {
                    if (photoPickerViewModel.avatarMode) {
                        Text("已选 1 张照片作为头像。确认后先作为头像草稿显示，点击“保存个人资料”后生效。")
                            .fontSize(13).fontColor(Color(0x61766B))
                        Button("使用这张照片作为头像").width(100.percent).height(48)
                            .backgroundColor(Color(0x176B55)).fontColor(Color.White)
                            .onClick({ _ => photoPickerViewModel.confirm() })
                    } else {
                        Text("已选 ${photoPickerViewModel.selectedLocalPhotos.size} 张同一盒药品的照片。确认后将通过电脑服务逐张发送给 DeepSeek，合并识别药名和日期，并清空原药品名称和日期。识别结果请核对，空白字段需手动补全。")
                            .fontSize(13).fontColor(Color(0x61766B))
                        Button("使用 ${photoPickerViewModel.selectedLocalPhotos.size} 张照片并识别").width(100.percent).height(48)
                            .backgroundColor(Color(0x176B55)).fontColor(Color.White)
                            .onClick({ _ => photoPickerViewModel.confirm() })
                    }
                }
            }.width(100.percent).padding(18)
        }.width(100.percent).height(100.percent)
    }
}
