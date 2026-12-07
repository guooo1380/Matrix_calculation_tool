import { webview } from '@kit.ArkWeb';
import { preferences } from '@kit.ArkData';
import { common, Want } from '@kit.AbilityKit';

const PREF_FILE: string = 'matrixcalc_settings';
const KEY_ACCEPTED: string = 'privacy_accepted_v1';
const POLICY_URL: string = 'https://guooo1380.github.io/Matrix_calculation_tool/privacy.html';

const POLICY_TEXT: string = [
  '本政策说明「矩阵计算工具」（以下简称“本应用”）如何处理你的信息。一句话：本应用不收集、不上传任何个人信息。',
  '',
  '一、我们收集的信息',
  '没有。本应用不要求注册账号，不索取手机号、位置、通讯录、相册、麦克风、摄像头等任何权限，也不含第三方统计、广告或崩溃上报 SDK。',
  '',
  '二、你的数据存在哪里',
  '你输入的矩阵数值、行列数、当前选择的运算，只保存在你设备本地（WebView 的本地存储中），用于下次打开时恢复上次状态。这些数据不会离开设备、不会上传服务器，卸载应用或清除应用数据后即被删除。',
  '',
  '三、网络访问',
  '本应用的全部界面与计算逻辑都打包在安装包内，不需要联网即可完成所有功能。应用运行时不发起任何网络请求。',
  '',
  '四、权限使用说明',
  '本应用未申请任何系统权限。',
  '',
  '五、第三方服务',
  '无。本应用不集成任何第三方 SDK。',
  '',
  '六、未成年人保护',
  '本应用是纯本地计算工具，不面向未成年人收集任何信息。若未成年人使用本应用，建议在监护人指导下进行。',
  '',
  '七、政策更新',
  '若本政策发生变更，我们会在应用新版本或在线页面上同步更新，并修改生效日期。',
  '',
  '八、联系我们',
  '如对本政策或应用有疑问，可发邮件至 2932537825@qq.com，或访问项目主页 github.com/guooo1380/Matrix_calculation_tool。'
].join('\n');

/**
 * 应用主页：用 Web 组件加载打包在 rawfile 里的单文件页面。
 * 页面本身与桌面版 / 网页版共用同一套 HTML/CSS/JS，计算全部在本地完成。
 *
 * 首次启动会弹出隐私政策弹窗，用户明确点击「同意并继续」后才可使用；
 * 同意状态写入本地 preferences，后续启动不再重复弹出，右上角保留「隐私政策」入口可随时重看。
 */
@Entry
@Component
struct Index {
  private controller: webview.WebviewController = new webview.WebviewController();
  private pref: preferences.Preferences | null = null;
  @State private accepted: boolean = false;
  @State private showConsent: boolean = false;

  aboutToAppear(): void {
    // 商店版不开启远程调试
    webview.WebviewController.setWebDebuggingAccess(false);
    this.loadPrefs();
  }

  private loadPrefs(): void {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      this.pref = preferences.getPreferencesSync(ctx, { name: PREF_FILE });
      this.accepted = this.pref.getSync(KEY_ACCEPTED, false) as boolean;
      this.showConsent = !this.accepted;
    } catch (err) {
      this.accepted = false;
      this.showConsent = true;
    }
  }

  private accept(): void {
    try {
      if (this.pref !== null) {
        this.pref.putSync(KEY_ACCEPTED, true);
        this.pref.flush();
      }
    } catch (err) {
      // 写盘失败也放行当前会话，不影响使用
    }
    this.accepted = true;
    this.showConsent = false;
  }

  private reject(): void {
    const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
    ctx.terminateSelf();
  }

  private openPolicy(): void {
    const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
    const want: Want = { action: 'ohos.want.action.viewData', uri: POLICY_URL };
    ctx.startAbility(want).catch(() => {
    });
  }

  build() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column() {
        Web({ src: $rawfile('index.html'), controller: this.controller })
          .javaScriptAccess(true)
          .domStorageAccess(true)
          .fileAccess(true)
          .imageAccess(true)
          .zoomAccess(false)
          .darkMode(WebDarkMode.Off)
          .verticalScrollBarAccess(false)
          .onErrorReceive(() => {
          })
          .width('100%')
          .height('100%')
      }
      .width('100%')
      .height('100%')

      if (this.accepted && !this.showConsent) {
        Button('隐私政策')
          .fontSize(11)
          .fontColor('#5b5f73')
          .backgroundColor('#EDEFF7')
          .height(26)
          .padding({ left: 10, right: 10 })
          .margin({ top: 8, right: 8 })
          .onClick(() => {
            this.showConsent = true;
          })
      }

      if (this.showConsent) {
        Column() {
          Column() {
            Text('隐私政策')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1f2430')
              .width('100%')
            Text('首次使用前，请阅读并同意以下隐私政策')
              .fontSize(12)
              .fontColor('#6b7280')
              .width('100%')
              .margin({ top: 6, bottom: 10 })
            Scroll() {
              Text(POLICY_TEXT)
                .fontSize(12.5)
                .lineHeight(20)
                .fontColor('#2b3240')
                .width('100%')
            }
            .layoutWeight(1)
            .width('100%')
            .scrollBar(BarState.Auto)
            .align(Alignment.TopStart)

            Row() {
              Text('查看完整版')
                .fontSize(12)
                .fontColor('#4338ca')
                .decoration({ type: TextDecorationType.Underline })
                .onClick(() => {
                  this.openPolicy();
                })
            }
            .width('100%')
            .margin({ top: 8, bottom: 4 })

            Row({ space: 10 }) {
              Button('不同意')
                .fontSize(13)
                .fontColor('#5b5f73')
                .backgroundColor('#EDEFF7')
                .layoutWeight(1)
                .onClick(() => {
                  this.reject();
                })
              Button('同意并继续')
                .fontSize(13)
                .fontColor(Color.White)
                .backgroundColor('#5b5be6')
                .layoutWeight(1.4)
                .onClick(() => {
                  this.accept();
                })
            }
            .width('100%')
            .margin({ top: 10 })
          }
          .padding(18)
          .width('92%')
          .height('78%')
          .backgroundColor(Color.White)
          .borderRadius(16)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .backgroundColor('rgba(15,18,30,0.55)')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F6F7FB')
  }
}
