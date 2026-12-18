import SwiftUI

/// The app is only a tiny container: it exists because iOS widgets must be
/// bundled inside an app. People launch it once after installing and then play
/// entirely from the Home Screen widget.
struct ContentView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                ZStack {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(Color(red: 0.976, green: 0.961, blue: 0.925))
                        .frame(width: 128, height: 128)
                        .overlay(
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .strokeBorder(Color.black.opacity(0.06), lineWidth: 1)
                        )
                    Image(systemName: "square.grid.3x3.fill")
                        .font(.system(size: 54, weight: .bold))
                        .foregroundStyle(Color(red: 0.145, green: 0.388, blue: 0.922))
                }
                .padding(.top, 28)

                Text("Кроссворд живёт в виджете")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .multilineTextAlignment(.center)

                Text("Это приложение нужно только для установки. Откройте его один раз, добавьте виджет на экран «Домой» — и разгадывайте кроссворд прямо там.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 16) {
                    step(number: "1", text: "Зажмите палец на пустом месте экрана «Домой».")
                    step(number: "2", text: "Нажмите «Добавить виджет» (или «+» в левом верхнем углу) и найдите в списке «Кроссворд».")
                    step(number: "3", text: "Выберите большой виджет и нажмите «Добавить виджет».")
                    step(number: "4", text: "В виджете нажимайте на клетки, выбирайте слово в подсказке и вводите буквы экранной клавиатурой.")
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                Text("Если виджет перестал открываться через несколько дней после установки, значит истёк срок бесплатной подписи Apple ID — переподпишите приложение (например, через AltStore или Sideloadly).")
                    .font(.footnote)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 24)
        }
    }

    private func step(number: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .background(Color.accentColor, in: Circle())
            Text(text)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
