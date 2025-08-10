# Deduce - Clue Game Tracker Architecture

## App Overview
A modern, intuitive Flutter app to help players track clues, suspects, weapons, and rooms during a game of Clue (Cluedo). The app provides a digital detective notebook with advanced deduction features.

## Core Features (MVP)
1. **Game Setup** - Configure players and game elements
2. **Clue Tracking Grid** - Mark what each player has/doesn't have
3. **Personal Notes** - Track observations and deductions
4. **Suggestion Tracker** - Log accusations and responses
5. **Game History** - View past games and patterns

## Technical Architecture

### Data Models
- `ClueGame` - Main game state with players and tracking data
- `Player` - Player information and known cards
- `Card` - Represents suspects, weapons, and rooms
- `Suggestion` - Track accusations and who showed what
- `GameNote` - Personal observations and deductions

### Key Screens
1. **HomePage** - Start new game, view history, app info
2. **GameSetupScreen** - Configure players and game variant
3. **GameTrackingScreen** - Main tracking interface with tabs
4. **SuggestionScreen** - Log and view suggestions/accusations
5. **NotesScreen** - Personal deduction notes
6. **GameHistoryScreen** - Past games and statistics

### Component Structure
- **Widgets**
  - `ClueTrackingGrid` - Interactive grid for marking clues
  - `PlayerCard` - Display player info and cards
  - `SuggestionCard` - Display suggestion history
  - `CardChip` - Individual card representation
  - `StatisticsCard` - Game statistics display

### Data Storage
- Local storage using SharedPreferences for game persistence
- JSON serialization for complex game states
- No external database dependencies

### State Management
- Built-in Flutter state management (setState)
- Stateful widgets for interactive components
- Provider pattern for shared game state if needed

## Implementation Priority
1. Create data models and storage utilities
2. Build game setup and player configuration
3. Implement main tracking grid interface
4. Add suggestion logging functionality
5. Create notes and history features
6. Polish UI/UX and add animations
7. Test and debug complete app