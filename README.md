# 🧬 Code DNA

> *Your GitHub profile, reimagined as a living organism.*

**Code DNA** is a Flutter app that transforms any GitHub developer's coding history into an animated, living organism — complete with a unique species classification, DNA strands, and multi-mode organism visualizations. Built with a cyberpunk/sci-fi aesthetic, it turns raw GitHub data into something alive.

---

## Preview

<table>
  <tr>
    <td><img src="https://github.com/user-attachments/assets/d3eaf18c-c93d-4faf-bd26-a9875ea03951" width="180"/></td>
    <td><img src="https://github.com/user-attachments/assets/dca7006f-9037-4cea-9a8e-418beeb43030" width="180"/></td>
    <td><img src="https://github.com/user-attachments/assets/92b69a29-0054-4df2-9988-11a61baa8fa2" width="180"/></td>
    <td><img src="https://github.com/user-attachments/assets/63852d1a-5c75-4a55-b62b-d4f7062b5f61" width="180"/></td>
  </tr>
  <tr>
    <td><img src="https://github.com/user-attachments/assets/70dade44-5987-46a5-baf5-628dcf31c3ea" width="180"/></td>
    <td><img src="https://github.com/user-attachments/assets/2484f7d7-ea8f-47cc-9f23-c55b17caebb1" width="180"/></td>
    <td><img src="https://github.com/user-attachments/assets/409cc85e-7de5-4a5c-a47d-09d2a9a23891" width="180"/></td>
    <td><img src="https://github.com/user-attachments/assets/a7990edf-1080-44ed-ba54-3667ad5a7f2c" width="180"/></td>
  </tr>
</table>

---

## Features

- **Living Organism Visualization** — Your GitHub stats rendered as an animated organism with heartbeat, breathing, and orbit animations
- **5 View Modes** — Normal, X-Ray, Neural, Cellular, and Heartbeat overlays
- **DNA Strands** — Animated double-helix strands scaled to your repository count
- **Species Classification** — Get classified as a Polyglot Phoenix, Kernel Hacker, Web Alchemist, Data Organism, Mobile Strider, and more based on your language patterns
- **Stats & Charts** — Language breakdowns, top repositories, and contribution metrics
- **Developer Comparison** — Compare two GitHub profiles side-by-side with dual organism views
- **Share / Export** — Screenshot your organism and share it anywhere
- **Deep Linking** — Direct profile access via `/dna/:username`

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.10.8+ |
| State Management | flutter_riverpod |
| Navigation | go_router |
| Networking | dio |
| Charts | fl_chart |
| Fonts | google_fonts (Share Tech Mono) |
| Animations | animated_text_kit, lottie |
| Share / Export | screenshot, share_plus |

---

## Getting Started

### Prerequisites

- Flutter SDK `>=3.10.8`
- A GitHub Personal Access Token → [github.com/settings/tokens](https://github.com/settings/tokens)

### Setup

```bash
# 1. Clone the repo
git clone https://github.com/NikhilYadav04/code_dna.git
cd code_dna

# 2. Install dependencies
flutter pub get

# 3. Create your .env file
echo GITHUB_TOKEN=your_token_here > .env

# 4. Run on emulator or device
flutter run --dart-define-from-file=.env
```

### Build

```bash
flutter build apk --dart-define-from-file=.env
```

---

## Environment Variables

Create a `.env` file at the project root (already in `.gitignore` — never commit it):

```
GITHUB_TOKEN=ghp_your_personal_access_token
```

The token is injected at compile time via `String.fromEnvironment('GITHUB_TOKEN')`. The app works without a token but will hit GitHub's unauthenticated rate limits (60 req/hr).

---

## Project Structure

```
lib/
├── core/
│   ├── constants/       # API endpoints
│   ├── router/          # GoRouter navigation & deep links
│   ├── theme/           # Cyberpunk color palette & dark theme
│   └── utils/           # DNA calculator, species classifier, haptics
├── data/
│   ├── models/          # GithubUser, Repo, DnaProfile, Species
│   ├── services/        # GitHub API client (Dio)
│   └── repositories/    # Data access layer
├── presentation/
│   ├── screens/         # Home, Organism, Stats, Species, Compare, Share
│   └── widgets/         # Organism painters, DNA strand, particle effects
├── providers/           # Riverpod providers
└── main.dart
```

---

## How It Works

1. Enter a GitHub username on the home screen
2. The app fetches your profile, repositories (up to 100), and per-repo language breakdowns via the GitHub API
3. `DnaCalculator` computes your organism's traits — body size (stars), heartbeat BPM (repo count), aura intensity (followers), DNA strand count
4. `SpeciesClassifier` assigns your species and rarity tier based on language patterns
5. Your organism comes alive with animated visualizations and particle effects

---

## License

MIT © [Nikhil Yadav](https://github.com/NikhilYadav04)
