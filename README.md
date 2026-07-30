TODO

- Implement drag and drop OK
- Determine how to use stacks of cards and draw them
    - Should I have a struct Stack with position and it has a list of Cards?
    - List of cards
    - Clickable card (The card in the front that can be moved to another stack)
    - The rest of the cards should be drawn behind.
    - Methods
        - Add card to stack
        - Determine if the card can be added to the stack.

- Need some sort of Board struct that manages all the board parts like stacks, the deck etc
- The board should implement the logic for drag and drop a card between stacks, from the 
- deck to a stack etc.

- Methods
    - active card that is being dragged. How to determine which stack the card belongs to?
    - Either you can have a stack id on the card object itself.
    - Or in getClickCard returns the card along with a pointer to the stack it belongs to
    - dropCard(card, source_stack)
        - A method that checks if this card is detected to be dropped near an existing stack,
          and checks if it can be put there. If so it removes it from its current stack and
          puts it into the new stack. (One cannot regret swapping stacks since the next card
          on the stack will become visible and clickable)
