package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.view_models.*
import ohos_app_cangjie_entry.ioc.*

@Component
public class SystemAlbumPage {
    @State var systemAlbumViewModel: SystemAlbumViewModel = ServiceLocator.instance.systemAlbumViewModel

    protected override func aboutToAppear(): Unit {
        systemAlbumViewModel.refresh()
    }

    func build() {
        Scroll {
            Column(space: 16) {
                sectionHeading("系统相册", "从设备媒体库中选择一张照片作为头像")
                Row(space: 12) {
                    Button("返回个人信息").onClick({ _ => systemAlbumViewModel.goBack() })
                    Button("刷新相册").enabled(!systemAlbumViewModel.busy)
                        .onClick({ _ => systemAlbumViewModel.refresh() })
                }
                Text("选择头像时会请求读取设备照片的权限；只在本次头像选择中读取系统相册，并将选中的照片复制到应用内。")
                    .fontSize(13).fontColor(Color(0x61766B)).width(100.percent)
                if (systemAlbumViewModel.albumMessage != "") {
                    Text(systemAlbumViewModel.albumMessage).fontSize(14).fontColor(Color(0x24735B))
                }
                if (systemAlbumViewModel.busy) {
                    Text("正在处理相册权限或读取照片，请稍候…").fontSize(14).fontColor(Color(0x61766B))
                }
                ForEach(systemAlbumViewModel.photos, itemGenerator: { uri: String, index: Int64 =>
                    Column(space: 8) {
                        Image(uri).width(100.percent).height(180).objectFit(ImageFit.Contain)
                        Button(if (systemAlbumViewModel.selectedPhoto == uri) { "已选择照片 ${index + 1}" } else { "选择照片 ${index + 1}" })
                            .backgroundColor(if (systemAlbumViewModel.selectedPhoto == uri) { Color(0x24735B) } else { Color(0x176B55) })
                            .fontColor(Color.White)
                            .onClick({ _ => systemAlbumViewModel.select(uri) })
                    }.width(100.percent).padding(12).backgroundColor(Color.White).borderRadius(16)
                })
                if (systemAlbumViewModel.selectedPhoto != "") {
                    Text("已选择 1 张照片作为头像。确认后先作为头像草稿显示，点击“保存个人资料”后生效。")
                        .fontSize(13).fontColor(Color(0x61766B))
                    Button("使用这张照片作为头像").width(100.percent).height(48)
                        .backgroundColor(Color(0x176B55)).fontColor(Color.White)
                        .onClick({ _ => systemAlbumViewModel.confirm() })
                }
            }.width(100.percent).padding(18)
        }.width(100.percent).height(100.percent)
    }
}
