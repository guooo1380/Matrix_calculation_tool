import { webview } from '@kit.ArkWeb';

/**
 * 应用主页：用 Web 组件加载打包在 rawfile 里的单文件页面。
 * 页面本身与桌面版 / 网页版共用同一套 HTML/CSS/JS，计算全部在本地完成。
 */
@Entry
@Component
struct Index {
  private controller: webview.WebviewController = new webview.WebviewController();

  aboutToAppear(): void {
    // 商店版不开启远程调试
    webview.WebviewController.setWebDebuggingAccess(false);
  }

  build() {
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
    .backgroundColor('#F6F7FB')
  }
}
