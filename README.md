# AI-Prompt-Overfitter

**Spends 3 hours optimizing a 3-minute prompt**

## Overview

AI-Prompt-Overfitter is a blockchain-based smart contract system built on the Stacks blockchain using Clarity. This project provides a sophisticated framework for managing prompt optimization workflows and tracking temperature-based model configurations through decentralized smart contracts.

## Project Description

This system consists of two primary smart contracts that work in tandem to deliver a comprehensive prompt engineering solution:

### 1. Synonym Sweeper
Eliminates 'just' and 'maybe' with ruthless efficiency. This contract provides functionality for:
- Analyzing text patterns and identifying unnecessary qualifiers
- Tracking efficiency metrics for text optimization
- Managing user-specific optimization profiles
- Recording optimization history and statistics

### 2. Temperature Mood Ring
Maps model temperature to seasonal affective vibes. This contract offers:
- Temperature configuration management for AI models
- Mood-based parameter adjustments
- Historical temperature setting tracking
- Seasonal configuration presets

## Features

- **Decentralized Text Optimization**: Immutable records of text transformations
- **User Profile Management**: Individual optimization preferences stored on-chain
- **Temperature Tracking**: Historical data for AI model configurations
- **Efficiency Metrics**: Quantifiable improvements in prompt quality
- **Transparent Operations**: All operations verifiable on the blockchain

## Smart Contracts

### synonym-sweeper.clar
Handles the core text analysis and optimization logic, including:
- Pattern detection for common filler words
- Optimization scoring algorithms
- User profile management
- Statistics aggregation

### temperature-mood-ring.clar
Manages AI model temperature configurations with:
- Temperature range validation
- Mood-based configuration presets
- Historical setting tracking
- User preference storage

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/umarubello7546-pixel/AI-Prompt-Overfitter.git

# Navigate to project directory
cd AI-Prompt-Overfitter

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Start local development environment
clarinet integrate
```

## Contract Architecture

The contracts follow best practices for Clarity development:
- Clear separation of concerns
- Comprehensive error handling
- Gas-efficient operations
- Secure data structures
- Immutable historical records

## Usage Examples

### Synonym Sweeper
```clarity
;; Optimize text by removing unnecessary qualifiers
(contract-call? .synonym-sweeper optimize-text "I just maybe think this is good")

;; Get user optimization statistics
(contract-call? .synonym-sweeper get-user-stats tx-sender)
```

### Temperature Mood Ring
```clarity
;; Set temperature configuration
(contract-call? .temperature-mood-ring set-temperature u75 "creative")

;; Get current mood configuration
(contract-call? .temperature-mood-ring get-mood-config "creative")
```

## Project Structure

```
AI-Prompt-Overfitter/
├── contracts/
│   ├── synonym-sweeper.clar
│   └── temperature-mood-ring.clar
├── tests/
│   ├── synonym-sweeper.test.ts
│   └── temperature-mood-ring.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Testing

Comprehensive test suites are provided for both contracts:

```bash
npm test
```

Tests cover:
- Core functionality
- Edge cases
- Error conditions
- Gas optimization
- Security considerations

## Security

This project follows security best practices:
- Input validation on all public functions
- Access control for sensitive operations
- Protection against common vulnerabilities
- Comprehensive error handling

## Contributing

Contributions are welcome! Please follow these steps:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Write/update tests
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Resources

- [Clarity Language Reference](https://docs.stacks.co/clarity/overview)
- [Clarinet Documentation](https://docs.hiro.so/clarinet)
- [Stacks Blockchain](https://www.stacks.co/)

## Contact

For questions or support, please open an issue on GitHub.

---

*Built with ❤️ on Stacks*
