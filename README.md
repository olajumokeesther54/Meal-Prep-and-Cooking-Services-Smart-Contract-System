# Meal Prep and Cooking Services Smart Contract System

A comprehensive Clarity smart contract system for managing meal preparation and cooking services on the Stacks blockchain.

## Overview

This system provides a decentralized platform for meal prep services that manages:

- **Weekly Meal Planning**: Custom meal plans based on dietary preferences and nutritional goals
- **Ingredient Sourcing**: Transparent tracking of ingredient origins and nutritional information
- **Pricing & Customization**: Dynamic pricing based on portion sizes and dietary requirements
- **Delivery Scheduling**: Flexible delivery windows with storage instructions
- **Allergen Management**: Comprehensive allergen tracking and dietary restriction support

## Architecture

The system consists of 5 independent smart contracts:

### 1. Meal Planning Contract (`meal-planning.clar`)
- Manages weekly meal plans and dietary preferences
- Tracks user preferences and meal history
- Handles meal plan creation and modification

### 2. Ingredient Management Contract (`ingredient-management.clar`)
- Tracks ingredient sourcing and suppliers
- Manages nutritional information database
- Handles ingredient availability and seasonality

### 3. Pricing Contract (`pricing.clar`)
- Calculates dynamic pricing based on portions and customizations
- Manages pricing tiers and discounts
- Handles payment processing and refunds

### 4. Delivery Contract (`delivery.clar`)
- Manages delivery scheduling and time slots
- Tracks delivery status and storage instructions
- Handles delivery address management

### 5. Allergen Management Contract (`allergen-management.clar`)
- Maintains comprehensive allergen database
- Tracks user allergen profiles and restrictions
- Provides allergen warnings and substitution suggestions

## Key Features

- **Decentralized**: No single point of failure
- **Transparent**: All pricing and ingredient information on-chain
- **Customizable**: Flexible meal plans and portion sizes
- **Safe**: Comprehensive allergen management
- **Efficient**: Optimized for gas costs and performance

## Data Types

### User Profile
- Principal address
- Dietary preferences (vegetarian, vegan, keto, etc.)
- Allergen restrictions
- Portion preferences
- Delivery preferences

### Meal Plan
- Plan ID
- User principal
- Week start date
- Meal selections
- Total cost
- Status (active, completed, cancelled)

### Ingredient
- Ingredient ID
- Name and description
- Nutritional information
- Allergen flags
- Supplier information
- Availability status

### Delivery
- Delivery ID
- User principal
- Scheduled date/time
- Address
- Storage instructions
- Status tracking

## Error Codes

- `ERR-NOT-AUTHORIZED (u100)`: User not authorized for action
- `ERR-INVALID-INPUT (u101)`: Invalid input parameters
- `ERR-NOT-FOUND (u102)`: Resource not found
- `ERR-ALREADY-EXISTS (u103)`: Resource already exists
- `ERR-INSUFFICIENT-FUNDS (u104)`: Insufficient payment
- `ERR-DELIVERY-CONFLICT (u105)`: Delivery time conflict
- `ERR-ALLERGEN-WARNING (u106)`: Allergen conflict detected

## Usage

### Creating a Meal Plan
1. Set dietary preferences using `set-dietary-preferences`
2. Create weekly meal plan with `create-meal-plan`
3. Customize portions with `update-portion-sizes`
4. Schedule delivery with `schedule-delivery`

### Managing Allergens
1. Set allergen profile with `set-allergen-profile`
2. Check meal compatibility with `check-allergen-compatibility`
3. Get substitution suggestions with `get-allergen-substitutions`

### Tracking Orders
1. View active meal plans with `get-user-meal-plans`
2. Track delivery status with `get-delivery-status`
3. View order history with `get-order-history`

## Testing

The system includes comprehensive tests using Vitest:

\`\`\`bash
npm test
\`\`\`

Tests cover:
- Contract deployment and initialization
- User registration and profile management
- Meal plan creation and modification
- Pricing calculations
- Delivery scheduling
- Allergen management
- Error handling and edge cases

## Deployment

Deploy contracts using Clarinet:

\`\`\`bash
clarinet deploy
\`\`\`

## Security Considerations

- All user data is associated with principal addresses
- Payment handling includes proper authorization checks
- Allergen management includes safety warnings
- Delivery scheduling prevents conflicts and unauthorized access

## Future Enhancements

- Integration with external nutrition APIs
- Multi-language support for dietary preferences
- Advanced meal recommendation algorithms
- Integration with IoT devices for delivery tracking
