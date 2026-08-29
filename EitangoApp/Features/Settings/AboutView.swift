import SwiftUI

/// このアプリについて。
///
/// 出典の表記は、App Review で書籍との提携を誤認されないためにアプリ内へ常設する必要がある。
/// あわせて、プライバシーポリシー・問い合わせ先という
/// 「審査で所在を確認される導線」をここ1か所にまとめている。
struct AboutView: View {
    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 12) {
                        Image("AppLogo")
                            .resizable()
                            .frame(width: 44, height: 44)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(AppConfig.appDisplayName).font(.headline)
                            Text(AppConfig.levelDisplayName)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Text("通信を一切行いません。学習の記録は端末内にのみ保存されます。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section {
                LabeledContent("収録語数", value: "1,900語")
                LabeledContent("料金", value: "無料")
            } footer: {
                // 「あとから課金される」という疑いを先に潰す。教育カテゴリでは購入導線の有無を
                // 気にする利用者が多く、審査でも料金表示の正確さを見られる。
                Text("すべての機能を無料でお使いいただけます。アプリ内課金・広告・サブスクリプションはありません。")
            }

            Section("リンク") {
                Link("プライバシーポリシー", destination: AppConfig.privacyPolicyURL)
                Link("使い方・お問い合わせ", destination: AppConfig.supportURL)
            }

            Section {
                Text(AppConfig.sourceNotice)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("このアプリについて")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        AboutView()
    }
}
