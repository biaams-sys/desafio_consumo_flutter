# 💧 HydroTracker — Controlar Consumo de Água

O **HydroTracker** é um aplicativo mobile focado na saúde e hidratação diária. Ele permite que o usuário registre o consumo diário de água, calculando a meta recomendada com base no peso corporal (35 mL por kg) e exibindo a porcentagem concluída em tempo real.

---

## 📷 Screenshots

| Tela Splash | Painel & Grade | Registrar Consumo |
| :---: | :---: | :---: |
| <img src="flutter_consumo_de_agua/assets/1.png" width="220" alt="Tela Splash"/> | <img src="flutter_consumo_de_agua/assets/2.png" width="220" alt="Tela Home Grid"/> | <img src="flutter_consumo_de_agua/assets/3.png" width="220" alt="Modal de Registro"/> |

---

## ✨ Funcionalidades

- **Cálculo Personalizado de Meta:** Baseado na média recomendada de 35 mL por quilo corporal ($35\text{ mL} \times \text{peso}$).
- **Visualização em Grade (Grid):** Exibição dos registros diários em cartões intuitivos e organizados.
- **Barra de Progresso Dinâmica:** Acompanhamento percentual do volume consumido em relação à meta total.
- **Tema Claro e Escuro:** Suporte a troca de tema direto na tela Splash.

---

## 🛠️ Tecnologias Utilizadas

- **Flutter** (Dart)
- **Material Design 3**
- **Shared Preferences** (`shared_preferences`)

---

## 📂 Estrutura do Projeto

desafio/hidratacao/
├── assets/
│   └── beber-agua.png
├── lib/
│   ├── home_screen.dart
│   ├── main.dart
│   ├── registro_agua.dart
│   └── splash_screen.dart
└── pubspec.yaml


---

##  Como Executar

1. Clone o repositório:
   ```bash
   git clone [https://github.com/seu-usuario/desafio.git](https://github.com/seu-usuario/desafio.git)
Acesse a pasta do projeto:

Bash
cd desafio/hidratacao
Instale as dependências:

Bash
flutter pub get
Execute a aplicação:

Bash
flutter run
