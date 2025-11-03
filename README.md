# Paint Swatch Indecision Orchestrator

A sophisticated blockchain-based system for analyzing paint color choices and their psychological impact on decision-making.

## Overview

The Paint Swatch Indecision Orchestrator is a Clarity smart contract system that helps users navigate the complexities of paint color selection. It expands limited color choices into comprehensive gradient systems while modeling the economic and psychological factors that contribute to paint selection paralysis.

## Description

**Expands 3 paint choices into a 64-shade gradient and a crisis of taste.**

This system addresses the universal challenge of paint selection by providing blockchain-verified color analysis and economic modeling for sample purchasing decisions.

## Smart Contracts

### 1. North Facing Wall Color Simulator

**Predicts how your beige becomes sorrow at 3pm**

This contract simulates the lighting conditions of north-facing walls throughout the day, helping users understand how their chosen paint colors will appear under varying natural light conditions. It models:

- Time-based light intensity changes
- Color temperature shifts
- Emotional impact assessments
- Seasonal variation effects

### 2. Sample Pot Economy Emulator

**Models the macroeconomics of buying 11 tiny cans to avoid buying 1 big can**

This contract provides economic analysis of paint sample purchasing behavior, calculating:

- Cost efficiency ratios between sample pots and full-size cans
- Decision paralysis metrics
- Waste factor analysis
- Optimal purchase strategies

## Features

- **Color Gradient Expansion**: Transform 3 base colors into 64 unique shades
- **Lighting Simulation**: Time-of-day and seasonal light analysis
- **Economic Modeling**: Cost-benefit analysis of sample vs. full-size purchases
- **Decision Support**: Quantified metrics for informed paint selection
- **Blockchain Verification**: Immutable record of color choices and analyses

## Technology Stack

- **Clarity**: Smart contract language for Stacks blockchain
- **Clarinet**: Development and testing framework
- **Stacks Blockchain**: Layer-1 blockchain for Bitcoin

## Use Cases

1. **Homeowners**: Make confident paint color decisions with data-driven insights
2. **Interior Designers**: Provide clients with quantified color analysis
3. **Paint Retailers**: Optimize sample pot inventory and pricing
4. **Behavioral Economists**: Study decision-making patterns in consumer choices

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Stacks wallet for contract deployment
- Node.js for testing suite

### Installation

```bash
git clone <repository-url>
cd Paint-Swatch-Indecision-Orchestrator
npm install
```

### Testing

```bash
clarinet check
clarinet test
```

### Deployment

```bash
clarinet deploy
```

## Contract Architecture

The system uses a modular approach with two independent contracts that can be used separately or together:

- **north-facing-wall-color-simulator**: Handles lighting and color analysis
- **sample-pot-economy-emulator**: Manages economic calculations

Both contracts maintain their own state and do not require cross-contract calls, ensuring simplicity and gas efficiency.

## Data Structures

### Color Representation
- RGB values with 8-bit precision
- HSL conversion for gradient generation
- Time-stamped color assessments

### Economic Metrics
- Price per unit volume calculations
- Purchase frequency tracking
- Decision time measurements

## Security Considerations

- Input validation on all color values
- Overflow protection in economic calculations
- Owner-only administrative functions
- Read-only public query functions

## Future Enhancements

- Integration with real-time weather data
- Machine learning models for personalized recommendations
- NFT-based color palette collections
- Multi-room coordination analysis

## Contributing

Contributions are welcome! Please submit pull requests with:
- Clear descriptions of changes
- Updated tests for new functionality
- Documentation updates

## License

MIT License - See LICENSE file for details

## Support

For questions or issues:
- Open a GitHub issue
- Contact the development team
- Join our community Discord

## Acknowledgments

Special thanks to the Stacks community and the Clarity language developers for providing robust tools for building decentralized applications.

---

*"Because choosing paint shouldn't be harder than blockchain development."*
