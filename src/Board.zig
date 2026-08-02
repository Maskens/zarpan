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

const stack_offset = global.CARD_WIDTH * 0.1;
var mouse_offset: rl.Vector2 = undefined;
var original_stack: ?*Stack = null;

pub const Board = struct {
    stacks: [7]Stack = undefined,
    selected_cards: std.ArrayList(Card),

    pub fn init(alloc: std.mem.Allocator, cards: std.ArrayList(Card)) !Board {
        // Fill stacks with cards
        var cards_mut = cards;

        var stacks: [7]Stack = undefined;

        for (0..7) |i| {
            const i_index: f32 = @as(f32, @floatFromInt(i));

            stacks[i] = try Stack.init(alloc, 
                .{ .x = 10 + i_index * ((global.CARD_WIDTH + stack_offset)), .y = 10 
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

        for (self.selected_cards.items) |*card| {
            card.draw();
        }
    }

    // Rename this method 
    pub fn get_selected_cards(self: *Board, alloc: std.mem.Allocator) !void {
        switch (drag_state) {
            .noop => {
                self.selected_cards.clearAndFree(alloc); //Remove any earlier selected cards

                if (rl.isMouseButtonDown(rl.MouseButton.left)) {
                    const mouse_position = rl.getMousePosition();

                    original_stack = self.get_cards_from_stack(mouse_position, alloc, &self.selected_cards);

                    if (original_stack != null) {
                        Log.log("Original stack %f", .{original_stack.?.position.x});
                    }

                    Log.log("Selected cards %d", .{self.selected_cards.items.len});
                    for (self.selected_cards.items) |card| {
                        Log.log("Foo %d", .{card.value});
                    }

                    if (self.selected_cards.items.len > 0) {
                        mouse_offset.x = mouse_position.x - self.selected_cards.items[0].rect_world.x;
                        mouse_offset.y = mouse_position.y - self.selected_cards.items[0].rect_world.y;
                        drag_state = .drag;
                    }

                }
            },
            .drag => {
                if (rl.isMouseButtonReleased(rl.MouseButton.left)) {
                    // Check if mouse is hoovering over any stack, then drop the cards there
                    // Otherwise put them back on the original stack
                    try original_stack.?.add_cards(self.selected_cards, alloc);
                    drag_state = DRAG_STATE.noop;
                }

                const mouse_position = rl.getMousePosition();
                for (self.selected_cards.items, 0..) |*card, i| {
                    const index = @as(f32, @floatFromInt(i));

                    card.rect_world.x = mouse_position.x - mouse_offset.x;
                    card.rect_world.y = mouse_position.y - mouse_offset.y + (index * global.CARD_STACK_OFFSET);
                }
            }
        }
    }

    fn get_cards_from_stack(
        self: *Board, 
        mouse_position: rl.Vector2, 
        alloc: std.mem.Allocator, 
        buffer: *std.ArrayList(Card)
    ) ?*Stack {

        for(&self.stacks) |*stack| {
            stack.get_selected_cards(mouse_position, alloc, buffer) catch {
                Log.log("Fail!", .{});
                return null;
            };

            if (buffer.items.len > 0) {
                Log.log("Buffer length!", .{});
                return stack;
            }
        }

        return null;
    }
};
