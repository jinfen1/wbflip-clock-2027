import SwiftUI
import WidgetKit

struct ContentView: View {
    var body: some View {
        VStack(spacing: 18) {
            Text("WB 翻页时钟")
                .font(.title.bold())

            Text("白底黑字机械翻页风格，适配 iPhone 主屏幕小组件。")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 10) {
                Text("安装到主屏幕")
                    .font(.headline)
                Text("1. 回到主屏幕，长按空白处进入编辑模式")
                Text("2. 点左上角的“+”或“编辑”")
                Text("3. 找到“WB 翻页时钟”，选择中号尺寸")
                Text("4. 完成后点“完成”")
            }
            .font(.subheadline)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))

            Spacer()
        }
        .padding()
        .onAppear {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}
