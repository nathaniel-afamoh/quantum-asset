# Quantum Asset Manager Protocol

[![License: ISC](https://img.shields.io/badge/License-ISC-blue.svg)](https://opensource.org/licenses/ISC)
[![Clarity Version](https://img.shields.io/badge/Clarity-3.0-orange)](https://clarity.tools)
[![Stacks](https://img.shields.io/badge/Stacks-Blockchain-purple)](https://stacks.org)

> Next-generation intelligent portfolio orchestration for the Stacks ecosystem

Quantum Asset Manager revolutionizes DeFi portfolio management through advanced algorithmic strategies and precision-engineered asset allocation. This protocol delivers enterprise-level portfolio automation with quantum-inspired optimization algorithms, enabling users to construct sophisticated investment strategies with mathematical precision.

## 🌟 Key Features

- **🎯 Multi-Asset Portfolio Construction**: Support for up to 10 tokens per portfolio with sophisticated allocation strategies
- **⚡ Dynamic Rebalancing Engine**: Automated rebalancing with customizable trigger mechanisms and cooldown periods
- **🔢 Precision Allocation System**: Basis point calculations ensuring accurate percentage distributions
- **🛡️ Advanced Risk Management**: Comprehensive validation layers and authorization controls
- **⛽ Gas-Optimized Architecture**: Designed specifically for Stacks L2 efficiency
- **🏦 Institutional-Grade Security**: Multi-layered authorization and validation systems

## 📋 Table of Contents

- [Architecture Overview](#architecture-overview)
- [Smart Contract Interface](#smart-contract-interface)
- [Installation & Setup](#installation--setup)
- [Usage Examples](#usage-examples)
- [Testing](#testing)
- [Protocol Constants](#protocol-constants)
- [Error Codes](#error-codes)
- [Contributing](#contributing)
- [License](#license)

## 🏗️ Architecture Overview

The Quantum Asset Manager Protocol consists of a single, comprehensive Clarity smart contract that manages:

### Core Components

1. **Portfolio Registry**: Central storage for all portfolio metadata
2. **Asset Allocation Engine**: Dynamic percentage-based allocation system
3. **User Portfolio Tracking**: Multi-portfolio support per user
4. **Rebalancing Mechanism**: Time-based cooldown system
5. **Protocol Administration**: Fee management and governance controls

### Data Structures

```clarity
;; Primary Portfolio Registry
(define-map Portfolios uint { ... })

;; Asset Allocation Mapping  
(define-map PortfolioAssets { portfolio-id: uint, token-id: uint } { ... })

;; User Portfolio Tracking
(define-map UserPortfolios principal (list 20 uint))
```

## 🔧 Smart Contract Interface

### Read-Only Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `get-portfolio` | Retrieves complete portfolio information | `portfolio-id: uint` |
| `get-portfolio-asset` | Fetches specific asset allocation data | `portfolio-id: uint, token-id: uint` |
| `get-user-portfolios` | Returns user's portfolio IDs | `user: principal` |
| `get-protocol-info` | Current protocol configuration | None |
| `calculate-rebalance-status` | Analyzes rebalancing requirements | `portfolio-id: uint` |

### Public Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `create-portfolio` | Creates new portfolio with token allocation | `tokens: (list 10 principal), percentages: (list 10 uint)` |
| `rebalance-portfolio` | Executes portfolio rebalancing | `portfolio-id: uint` |
| `update-portfolio-allocation` | Updates asset target allocation | `portfolio-id: uint, token-id: uint, percentage: uint` |
| `deactivate-portfolio` | Deactivates a portfolio | `portfolio-id: uint` |
| `update-protocol-fee` | Updates protocol fee (admin only) | `new-fee: uint` |

## 🚀 Installation & Setup

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0+
- [Node.js](https://nodejs.org/) v18+
- [Stacks Wallet](https://wallet.hiro.so/) for testnet interactions

### Clone & Install

```bash
git clone https://github.com/nathaniel-afamoh/quantum-asset.git
cd quantum-asset
npm install
```

### Environment Setup

```bash
# Initialize Clarinet project (if needed)
clarinet integrate

# Check contract syntax
clarinet check

# Run tests
npm test

# Run tests with coverage
npm run test:report
```

## 💡 Usage Examples

### Creating a Portfolio

```clarity
;; Create a balanced portfolio with STX and USDC
(contract-call? .quantum-asset create-portfolio 
  (list 'SP000000000000000000002Q6VF78.pox
        'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE.sip-010-trait-ft-standard)
  (list u5000 u5000)) ;; 50% each in basis points
```

### Rebalancing a Portfolio

```clarity
;; Rebalance portfolio ID 1
(contract-call? .quantum-asset rebalance-portfolio u1)
```

### Updating Allocations

```clarity
;; Update token 0 allocation to 60%
(contract-call? .quantum-asset update-portfolio-allocation u1 u0 u6000)
```

## 🧪 Testing

The project uses Vitest with the Clarinet SDK for comprehensive testing:

```bash
# Run all tests
npm test

# Run tests in watch mode
npm run test:watch

# Generate coverage report
npm run test:report
```

### Test Structure

```typescript
import { describe, expect, it } from "vitest";

describe("Quantum Asset Manager Tests", () => {
  it("should create portfolio successfully", () => {
    // Test implementation
  });
  
  it("should validate portfolio allocations", () => {
    // Test implementation  
  });
});
```

## ⚙️ Protocol Constants

| Constant | Value | Description |
|----------|--------|------------|
| `MAX-TOKENS-PER-PORTFOLIO` | 10 | Maximum tokens per portfolio |
| `BASIS-POINTS` | 10,000 | Percentage calculation base (100%) |
| `MAX-USER-PORTFOLIOS` | 20 | Maximum portfolios per user |
| `REBALANCE-COOLDOWN-BLOCKS` | 144 | Blocks between rebalances (~24 hours) |

## ❌ Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | `ERR-NOT-AUTHORIZED` | Unauthorized access attempt |
| 101 | `ERR-INVALID-PORTFOLIO` | Portfolio not found or invalid |
| 102 | `ERR-INSUFFICIENT-BALANCE` | Insufficient token balance |
| 103 | `ERR-INVALID-TOKEN` | Invalid token address |
| 104 | `ERR-REBALANCE-FAILED` | Rebalancing operation failed |
| 105 | `ERR-PORTFOLIO-EXISTS` | Portfolio already exists |
| 106 | `ERR-INVALID-PERCENTAGE` | Invalid percentage value |
| 107 | `ERR-MAX-TOKENS-EXCEEDED` | Too many tokens in portfolio |
| 108 | `ERR-LENGTH-MISMATCH` | Array length mismatch |
| 109 | `ERR-USER-STORAGE-FAILED` | User storage operation failed |
| 110 | `ERR-INVALID-TOKEN-ID` | Invalid token ID |

## 🛣️ Roadmap

- [ ] **Phase 1**: Core portfolio management functionality ✅
- [ ] **Phase 2**: Advanced rebalancing algorithms
- [ ] **Phase 3**: Yield farming integration  
- [ ] **Phase 4**: Cross-chain asset support
- [ ] **Phase 5**: AI-powered allocation strategies

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Workflow

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass (`npm test`)
6. Commit your changes (`git commit -m 'Add amazing feature'`)
7. Push to the branch (`git push origin feature/amazing-feature`)
8. Open a Pull Request

## 📄 License

This project is licensed under the ISC License - see the [LICENSE](LICENSE) file for details.
