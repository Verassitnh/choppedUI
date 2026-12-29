import SwiftUI

extension View {
    public func edgeToEdgeSheet<Sheet: View>(isPresented: Binding<Bool>,
                                             @ViewBuilder content: @escaping (_ dismiss: @escaping () -> Void) -> Sheet) -> some View {
        modifier(EdgeToEdgeSheet(isPresented: isPresented, sheet: content))
    }
}

private struct EdgeToEdgeSheet<Sheet: View>: ViewModifier {
    @Binding var isPresented: Bool
    let sheet: (@escaping () -> Void) -> Sheet
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var animation: Animation {
        reduceMotion ? .easeOut(duration: 0.2) : .spring(response: 0.4, dampingFraction: 0.9)
    }

    private func dismiss() {
        withAnimation(animation) { isPresented = false }
    }

    func body(content: Content) -> some View {
        content
            .overlay {
                ZStack {
                    if isPresented {
                        CH.bg.opacity(0.65)
                            .ignoresSafeArea()
                            .onTapGesture { dismiss() }
                            .accessibilityHidden(true)
                            .transition(.opacity)
                        sheet(dismiss)
                            .accessibilityAddTraits(.isModal)
                            .transition(reduceMotion ? .opacity : .move(edge: .bottom))
                            .zIndex(1)
                    }
                }
                .animation(animation, value: isPresented)
                .ignoresSafeArea(.keyboard)
            }
    }
}
