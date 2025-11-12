## Summary

This PR introduces two smart contracts that analyze bookmark management behavior on the Stacks blockchain. The contracts provide quantifiable metrics for common bookmark organization anti-patterns.

## Contracts Implemented

### 1. deep-nesting-usability-inverse.clar (357 lines)

Tracks the correlation between bookmark folder depth and retrieval success rates.

**Key Features:**
- Register bookmarks with associated folder depth (up to 50 levels)
- Record retrieval attempts with success/failure tracking
- Calculate impossibility scores based on nesting depth
- Maintain user-specific statistics (average depth, total attempts, success rate)
- Provide depth-level analytics across all users
- Generate usability scores inversely proportional to folder depth

**Main Functions:**
- `register-bookmark`: Add new bookmark with folder depth
- `record-retrieval-attempt`: Log retrieval success/failure
- `deactivate-bookmark`: Remove bookmark from active tracking
- `get-usability-score`: Calculate bookmark accessibility metrics
- `get-global-stats`: View system-wide retrieval statistics

**Data Structures:**
- Bookmarks map with owner, URL, depth, and retrieval stats
- User statistics tracking total bookmarks and performance
- Depth analytics aggregating data by folder level
- User bookmark indexing for efficient lookup

### 2. bookmark-bar-overflow-crisis.clar (418 lines)

Monitors bookmark bar capacity and detects when icons become unreadable due to overflow.

**Key Features:**
- Initialize customizable bookmark bars with pixel width configuration
- Add bookmarks with automatic icon width calculation
- Detect overflow events when icons fall below readable size (16px)
- Calculate crisis levels from 0 (healthy) to 5 (catastrophic)
- Generate readability scores (0-100) based on icon dimensions
- Track overflow history per user
- Aggregate crisis analytics across severity levels

**Main Functions:**
- `initialize-bar`: Set up user bookmark bar with width
- `add-bookmark`: Add bookmark with automatic overflow detection
- `remove-bookmark`: Remove bookmark and recalculate metrics
- `update-bar-width`: Adjust bar width and recalculate crisis level
- `check-overflow-status`: Get current overflow state
- `get-readability-score`: Calculate visual usability metrics

**Crisis Levels:**
- Level 0: Healthy (≥32px icon width)
- Level 1: Crowded (24-31px)
- Level 2: Tight (20-23px)
- Level 3: Critical (16-19px)
- Level 4: Severe (12-15px)
- Level 5: Catastrophic (<12px)

## Technical Implementation

**Clarity Features Used:**
- Maps for user-specific and indexed data storage
- Data variables for global counters
- Response types with comprehensive error handling
- Private helper functions for calculations
- Read-only functions for safe queries
- Principal-based access control

**Security Measures:**
- Owner validation for all state-modifying operations
- Input bounds checking (depth limits, bar capacity)
- Assertion-based error handling
- Separate read-only interfaces

**Code Quality:**
- Clean, documented Clarity syntax
- Modular function design
- Comprehensive error codes
- No cross-contract dependencies
- Total: 775 lines of production code

## Testing

Contracts pass `clarinet check` with only standard warnings about unchecked input (expected for user-supplied data).

## Deployment Readiness

- ✅ Syntax validated
- ✅ No compilation errors
- ✅ Independent contracts (no trait dependencies)
- ✅ Comprehensive error handling
- ✅ Read-only query functions provided
- ✅ Documentation complete

## Use Cases

**Deep Nesting Analysis:**
- Quantify the futility of over-organized bookmark folders
- Correlate organization complexity with actual usage
- Identify optimal folder depth thresholds
- Track long-term retrieval patterns

**Bookmark Bar Monitoring:**
- Prevent visual overflow before it happens
- Alert users when approaching critical capacity
- Analyze relationship between bookmark count and usability
- Provide data-driven capacity recommendations

## Future Enhancements

Potential improvements for future iterations:
- Browser extension integration for automatic tracking
- Visualization tools for depth/overflow analytics
- Recommendations engine based on usage patterns
- Export functionality for personal data analysis
- Social comparison features (anonymized)

## Notes

These contracts satirically document common digital organization behaviors while providing genuine analytical value. The metrics generated can inform better bookmark management practices and UI/UX decisions for browser developers.
