package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_common_library.models.*
import ohos_app_cangjie_common_library.view_models.*
import ohos_app_cangjie_entry.ioc.*

@Component
public class ProfilePage {
    @State var profileViewModel: ProfileViewModel = ServiceLocator.instance.profileViewModel

    @Builder
    func detailHeader(title: String) {
        Row(space: 12) {
            Button("‹ 返回").height(36).fontSize(13).backgroundColor(Color(0xE5EDE8))
                .fontColor(Color(0x38584B))
                .onClick({ _ => profileViewModel.goBack() })
            Text(title).fontSize(22).fontWeight(FontWeight.Bold).fontColor(Color(0x163C30))
        }.width(100.percent)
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

    @Builder
    func avatarChoice(label: String) {
        Button(label).layoutWeight(1).height(44).fontSize(22)
            .backgroundColor(choiceColor(profileViewModel.avatarSymbol == label))
            .onClick({ _ => profileViewModel.chooseProfileAvatar(label) })
    }

    @Builder
    func genderChoice(label: String) {
        Button(label).layoutWeight(1).height(40).fontSize(13)
            .backgroundColor(choiceColor(profileViewModel.gender == label))
            .fontColor(choiceText(profileViewModel.gender == label))
            .onClick({ _ => profileViewModel.chooseProfileGender(label) })
    }

    func build() {
        Scroll {
            Column(space: 16) {
                detailHeader("个人信息")
                Column(space: 16) {
                    Row {
                        avatarBadge(84.0)
                    }.width(100.percent).justifyContent(FlexAlign.Center)
                    Text("选择头像").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                    Row(space: 10) {
                        avatarChoice("🏡")
                        avatarChoice("😊")
                        avatarChoice("🌿")
                        avatarChoice("🩺")
                    }.width(100.percent)
                    Button("从系统相册选择头像")
                        .width(100.percent).height(46).fontSize(14)
                        .backgroundColor(Color(0x176B55)).fontColor(Color.White).borderRadius(12)
                        .onClick({ _ => profileViewModel.chooseSystemAlbumAvatar() })
                    Text("会请求读取设备照片的权限，仅用于选择头像；选中的照片会复制到应用内，保存个人资料后生效。")
                        .fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                    Button("从本机已导入照片选择")
                        .width(100.percent).height(46).fontSize(14)
                        .backgroundColor(Color(0xE5EDE8)).fontColor(Color(0x38584B)).borderRadius(12)
                        .onClick({ _ => profileViewModel.chooseProfilePhoto() })
                    Text("本机照片来自导入到应用目录的图片，不需要系统相册权限；选中的照片同样会保存为应用内头像副本。")
                        .fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                    Text("昵称").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                    TextInput(text: profileViewModel.nickname, placeholder: "请输入昵称")
                        .height(48).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                        .onChange({ value: String => profileViewModel.nickname = value; profileViewModel.profileMessage = "" })
                    Text("性别").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                    Row(space: 8) {
                        genderChoice("男")
                        genderChoice("女")
                        genderChoice("其他")
                        genderChoice("保密")
                    }.width(100.percent)
                    Row(space: 12) {
                        Column(space: 6) {
                            Text("身高（cm）").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                            TextInput(text: profileViewModel.height, placeholder: "选填，例如 170")
                                .height(48).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                                .onChange({ value: String => profileViewModel.height = value; profileViewModel.profileMessage = "" })
                        }.layoutWeight(1)
                        Column(space: 6) {
                            Text("体重（kg）").fontSize(13).fontColor(Color(0x52655F)).width(100.percent)
                            TextInput(text: profileViewModel.weight, placeholder: "选填，例如 65")
                                .height(48).backgroundColor(Color(0xF1F5EF)).borderRadius(12)
                                .onChange({ value: String => profileViewModel.weight = value; profileViewModel.profileMessage = "" })
                        }.layoutWeight(1)
                    }.width(100.percent)
                    Button("保存个人资料").width(100.percent).height(48).fontSize(16)
                        .backgroundColor(Color(0x176B55)).borderRadius(14)
                        .onClick({ _ => profileViewModel.saveProfile() })
                    if (profileViewModel.profileMessage != "") {
                        Text(profileViewModel.profileMessage).fontSize(13).fontColor(Color(0x24735B)).width(100.percent)
                    }
                    Text("这些信息只保存在本机，不会上传到云端。身高和体重为选填项。")
                        .fontSize(12).fontColor(Color(0x61766B)).width(100.percent)
                }.width(100.percent).padding(18).backgroundColor(Color.White).borderRadius(18)
            }.width(100.percent).padding(left: 18, right: 18, top: 8, bottom: 28)
        }.width(100.percent).height(100.percent).scrollBar(BarState.Off)
    }
}
