# Switchboard Reset Interact Action

## Package Information

- **Name:** jivas/switchboard_reset_interact_action
- **Author:** V75 Inc.
- **Archetype:** SwitchboardResetInteractAction
- **Version:** 0.1.0

## Meta Information

- **Title:** Switchboard Reset Interact Action
- **Description:** Allows users to opt-out of their currently selected agent subscription.
- **Group:** core
- **Type:** interact_action

## Configuration

- **Singleton:** true
- **Order:**
  - **Weight:** -15
  - **After:** jivas/intent_interact_action
  - **Before:** jivas/persona_interact_action

## Dependencies

- **Jivas:** ~2.1.0
- **Actions:**
  - jivas/intent_interact_action: ~0.1.0
  - jivas/persona_interact_action: ~0.1.0

This package is designed to allow users to reset their agent subscription. It is classified as a custom interact action and is configured to function as a singleton, ensuring only one instance is active at any given time. The package depends on the Jivas library and specific actions: `intent_interact_action` and `persona_interact_action`.
