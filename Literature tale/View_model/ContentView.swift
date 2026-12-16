import SwiftUI
import FoundationModels

struct ContentView: View {
    @State var estaMudo: Bool = false
    @State var mostrarAboutMe: Bool = false
    @State private var mostrarAvisoOrientacao = true
    @State private var opacidadeAviso: Double = 1
    // Controla todas as telas da história (ver Navigation/AppRouter.swift)
    @State private var router = AppRouter()
    @State private var progress = StoryProgress()
    @Environment(\.accessibilityReduceMotion) var reduzirMovimento //Acessibilidade

    var body: some View {
        // O app inteiro fica no palco de 1194 x 834 (ver Effects/DesignStage.swift),
        // então ele fica igual em todos os iPads
        DesignStage {
            NavigationStack(path: $router.path) {
                GeometryReader { geo in
                    let altura = geo.size.height
                    let largura = geo.size.width
                    
                    let zoom = max(largura / 549, altura / 287)
                
                    let centroDaLousa = UnitPoint(x: 0.5, y: 0.46)
                    ZStack {
                        ZStack {
                            Image("Tela de início")
                                .resizable()
                                .scaledToFill()
                                .frame(width: largura, height: altura)

                            Image("Lousa")
                                .position(x: largura * 0.5, y: altura * 0.46)
                                .accessibilityHidden(true)

                            Image("Janela")
                                .resizable()
                                .scaledToFit()
                                .frame(width: largura * 0.145, height: altura * 0.41)
                                .position(x: largura * 0.075, y: altura * 0.44)
                                .accessibilityHidden(true)

                            Image("Livros")
                                .resizable()
                                .scaledToFit()
                                .frame(width: largura * 0.14, height: altura * 0.53)
                                .position(x: largura * 0.95, y: altura * 0.48)
                                .accessibilityHidden(true)

                            // iPad + texto dentro da lousa: somem depois de 7 segundos,
                            // deixando só os botões na tela.
                            if mostrarAvisoOrientacao {
                                VStack(spacing: 10) {
                                    Ipad()
                                    Text("Use this app in landscape right orientation.")
                                        .bold()
                                        .foregroundColor(.white)
                                        .font(.system(size: 22))
                                        .multilineTextAlignment(.center)
                                }
                                .position(x: largura * 0.5, y: altura * 0.46)
                                .opacity(opacidadeAviso)
                                .accessibilityHidden(opacidadeAviso == 0)
                            }

                            // Botões lado a lado embaixo da lousa
                            HStack(spacing: 40) {
                                // Só este botão leva para a House_view
                                Button {
                                    router.go(to: .house)
                                } label: {
                                    Text("Continue")
                                        .font(.system(size: 28, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .frame(width: 220, height: 60)
                                        .background(estaMudo ? Color.gray : Color.corFonteInicio,
                                                    in: Capsule())
                                        .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                                }

                                Button {
                                    withAnimation(.easeInOut(duration: reduzirMovimento ? 0.3 : 0.8)) {
                                        mostrarAboutMe = true
                                    }
                                } label: {
                                    Text("About me")
                                        .font(.system(size: 28, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .frame(width: 220, height: 60)
                                        .background(estaMudo ? Color.gray : Color.corFonteInicio,
                                                    in: Capsule())
                                        .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                                }
                            }
                            .position(x: largura * 0.5, y: altura * 0.73)
                        }
                        // Zoom na lousa (com Reduce Motion ligado, não tem zoom, só fade)
                        .scaleEffect(mostrarAboutMe && !reduzirMovimento ? zoom : 1, anchor: centroDaLousa)
                        .allowsHitTesting(!mostrarAboutMe)
                        .accessibilityHidden(mostrarAboutMe)

                        if mostrarAboutMe {
                            About_me_view()
                                .overlay(alignment: .topLeading) {
                                    Button {
                                        withAnimation(.easeInOut(duration: reduzirMovimento ? 0.3 : 0.8)) {
                                            mostrarAboutMe = false
                                        }
                                    } label: {
                                        Label("Back", systemImage: "chevron.left")
                                            .font(.system(size: 24, weight: .semibold))
                                            .foregroundStyle(.white)
                                            .padding(.horizontal, 20)
                                            .frame(height: 50)
                                            .background(Color.corFonteInicio, in: Capsule())
                                    }
                                    .padding(.top, 40)
                                    .padding(.leading, 40)
                                }
                               //Voice over na hora de voltar a tela
                                .accessibilityAction(.escape) {
                                    withAnimation(.easeInOut(duration: reduzirMovimento ? 0.3 : 0.8)) {
                                        mostrarAboutMe = false
                                    }
                                }
                                .transition(reduzirMovimento
                                            ? .opacity
                                            : .opacity.combined(with: .scale(scale: 1 / zoom, anchor: centroDaLousa)))
                                .zIndex(1)
                        }
                    }
                }
                .ignoresSafeArea()
                // Depois de 7 segundos, o iPad e o texto somem devagar e sobram só os botões
                .task {
                    try? await Task.sleep(for: .seconds(5))
                    withAnimation(.easeInOut(duration: reduzirMovimento ? 0.3 : 1.5)) {
                        opacidadeAviso = 0
                    }
                    try? await Task.sleep(for: .seconds(reduzirMovimento ? 0.3 : 1.5))
                    mostrarAvisoOrientacao = false
                }
                // Qual tela abrir para cada cena do caminho
                .navigationDestination(for: StoryScene.self) { scene in
                    switch scene {
                    case .house: House_view()
                    case .schoolCard: Cartela_view()
                    case .highSchool: High_school()
                    case .paperCard: Cartela_papel_view()
                    case .actuallyHouse: Casa_atual_view()
                    }
                }
                // Aquecimento da IA: pede para a Apple já carregar o modelo na memória,
                // assim a explicação da lousa começa mais rápido. Não gera texto nem trava a tela.
                .onAppear {
                    if Authentication.estaDisponivel, #available(iOS 26, *) {
                        LanguageModelSession(instructions: Instructions.Behavior_IA).prewarm()
                    }
                }
            }
        }
        // Todas as telas da história recebem o mesmo router
        .environment(router)
        .environment(progress)
    }
}

// Struct do Ipad para depois ser usada na Content View
struct Ipad: View {
    @State private var girar = false

    var body: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(
                LinearGradient(
                    colors: [
                        Color(red: 1.0, green: 0.82, blue: 0.65).opacity(0.01),
                        Color(red: 1.0, green: 0.76, blue: 0.60).opacity(0.01),
                        Color(red: 1.0, green: 0.72, blue: 0.55).opacity(0.01)
                    ],
                    startPoint: .bottom,
                    endPoint: .top)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(.white, lineWidth: 6)
            )
            .overlay(alignment: .bottom) {
                Capsule()
                    .fill(.white)
                    .frame(width: 40, height: 5)
                    .padding(.bottom, 12)
            }
            .frame(width: 160, height: 160)
            .rotationEffect(.degrees(girar ? 90 : 0))
            .frame(width: 200, height: 200)
            .shadow(color: .black.opacity(0.1), radius: 10, y: 6)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.2)
                    .delay(0.5)
                    .repeatForever(autoreverses: true)) {
                        girar = true
                    }
            }
    }
}

#Preview(traits: .landscapeRight) {
    ContentView()
}
