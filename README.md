# Bookmark Folder Organization Theater

A Clarity smart contract system that documents elaborate folder structures for links you'll never revisit. This project explores the paradox of bookmark organization through two analytical contracts that measure the inverse relationship between bookmark organization complexity and actual usability.

## Overview

The Bookmark Folder Organization Theater system provides blockchain-based analytics for bookmark management behaviors, focusing on two key phenomena:

1. **Deep Nesting Usability Inverse**: Correlates folder depth with retrieval impossibility
2. **Bookmark Bar Overflow Crisis**: Measures when icons become unreadable dots

## Contracts

### deep-nesting-usability-inverse.clar

This contract tracks and analyzes the relationship between bookmark folder depth and the likelihood of ever retrieving those bookmarks. It implements:

- Bookmark folder structure tracking with depth measurement
- Retrieval attempt logging and success rate calculation
- Statistical correlation between nesting depth and retrieval impossibility
- User-specific folder organization patterns
- Depth score calculation based on nesting levels

**Key Features:**
- Register bookmarks with associated folder depth
- Track retrieval attempts and success rates
- Calculate usability scores inversely proportional to folder depth
- Query folder statistics and retrieval patterns
- Generate depth-based impossibility metrics

### bookmark-bar-overflow-crisis.clar

This contract monitors bookmark bar capacity and measures the critical point where bookmark icons become unreadable dots due to overflow. Features include:

- Bookmark bar capacity tracking
- Icon width calculation based on bookmark count
- Overflow detection and crisis level measurement
- Visual readability scoring
- User notification triggers for overflow events

**Key Features:**
- Add bookmarks to the bar with metadata
- Calculate real-time icon dimensions
- Detect readability thresholds
- Monitor overflow crisis levels
- Track user-specific bar saturation

## Technical Details

- **Language**: Clarity
- **Blockchain**: Stacks
- **Development Tool**: Clarinet
- **Contract Type**: Independent smart contracts (no cross-contract calls)

## Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Bookmark-Folder-Organization-Theater

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

## Usage

### Deep Nesting Usability Inverse

```clarity
;; Register a bookmark with folder depth
(contract-call? .deep-nesting-usability-inverse register-bookmark "https://example.com" u5)

;; Record a retrieval attempt
(contract-call? .deep-nesting-usability-inverse record-retrieval-attempt u1 true)

;; Get folder statistics
(contract-call? .deep-nesting-usability-inverse get-folder-stats u5)
```

### Bookmark Bar Overflow Crisis

```clarity
;; Add bookmark to bar
(contract-call? .bookmark-bar-overflow-crisis add-bookmark "My Site" "https://example.com")

;; Check overflow status
(contract-call? .bookmark-bar-overflow-crisis check-overflow-status tx-sender)

;; Get readability score
(contract-call? .bookmark-bar-overflow-crisis get-readability-score tx-sender)
```

## Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test tests/deep-nesting-usability-inverse_test.ts
```

## Project Structure

```
Bookmark-Folder-Organization-Theater/
├── contracts/
│   ├── deep-nesting-usability-inverse.clar
│   └── bookmark-bar-overflow-crisis.clar
├── tests/
│   ├── deep-nesting-usability-inverse_test.ts
│   └── bookmark-bar-overflow-crisis_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Smart Contract Architecture

### Data Structures

Both contracts utilize Clarity's native data structures:
- Maps for user-specific data storage
- Variables for global state tracking
- Response types for error handling
- Principal types for user identification

### Security Considerations

- All functions validate caller permissions
- Input sanitization for depth and count values
- Overflow protection in calculations
- Read-only functions for safe queries

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure `clarinet check` passes
5. Submit a pull request

## Development

```bash
# Create new contract
clarinet contract new <contract-name>

# Check contract syntax
clarinet check

# Run Clarinet console
clarinet console

# Deploy to devnet
clarinet integrate
```

## License

MIT License - see LICENSE file for details

## Acknowledgments

This project satirically explores the common behavior of over-organizing bookmarks into elaborate folder structures that ultimately reduce usability. The smart contracts provide quantifiable metrics for these phenomena, turning digital hoarding patterns into blockchain-verified statistics.

## Support

For issues, questions, or contributions, please open an issue on the GitHub repository.
