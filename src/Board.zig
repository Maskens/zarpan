const std = @import("std");
const rl = @import("raylib");
const Stack = @import("Stack.zig").Stack;
const Card = @import("Card.zig").Card;
const Log = @import("Log.zig");
const global = @import("glob.zig");

// ** Drag state machines vars
const DRAG_STATE = enum {
    noop,
    drag
};

var drag_state = DRAG_STATE.noop;

pub const Board = struct {
    stacks: [7]Stack = undefined,
    selected_cards: std.ArrayList(Card),

    // Implement drag and drop
    // Move a card between stacks
    // Draw stacks
    pub fn init(alloc: std.mem.Allocator, cards: std.ArrayList(Card)) !Board {
        // Fill stacks with cards
        var cards_mut = cards;

        var stacks: [7]Stack = undefined;

        for (0..7) |i| {
            const i_index: f32 = @as(f32, @floatFromInt(i));

            stacks[i] = try Stack.init(alloc, 
                .{ .x = 10 + i_index * ((global.CARD_WIDTH * global.CARD_SCALE_FACTOR + 15)), .y = 10 
                }
            );

            const number_of_cards: usize = i + 1;
            for (0..number_of_cards) |_| {
                const card = cards_mut.pop();

                if (card == null) {
                    break;
                }

                try stacks[i].add_card(card.?, alloc);
            }
        }

        return Board {
            .stacks = stacks,
            .selected_cards = try std.ArrayList(Card).initCapacity(alloc, 10)
        };
    }

    pub fn de_init(self: *Board, alloc: std.mem.Allocator) void {
        for (0..7) |i| {
            self.stacks[i].de_init(alloc);
        }
        self.selected_cards.deinit(alloc);
    }
    
    pub fn draw(self: *Board) void {
        for (0..7) |i| {
            self.stacks[i].draw();
        }
    }

    // Get cards from a stack
    pub fn get_selected_cards(self: *Board, alloc: std.mem.Allocator) !void {
        switch (drag_state) {
            .noop => {

                self.selected_cards.clearAndFree(alloc); //Remove any earlier selected cards

                if (rl.isMouseButtonDown(rl.MouseButton.left)) {
                    const mouse_position = rl.getMousePosition();

                    // Todo: Check all stacks for selected cards
                    try self.stacks[0].get_selected_cards(mouse_position, alloc, &self.selected_cards);

                    Log.log("Selected cards %d", .{self.selected_cards.items.len});
                    for (self.selected_cards.items) |card| {
                        Log.log("Foo %d", .{card.value});
                    }
                    drag_state = .drag;
                }
            },
            .drag => {
                // NOOP
            }
        }
    }
};
