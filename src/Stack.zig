const std = @import("std");
const rl = @import("raylib");
const Log = @import("Log.zig");
const Card = @import("Card.zig").Card;
const global = @import("glob.zig");

pub const Stack = struct {
    position: rl.Vector2,
    cards: std.ArrayList(Card),

    pub fn init(alloc: std.mem.Allocator, position: rl.Vector2) !Stack {
        return Stack {
            .position = position,
            .cards = try std.ArrayList(Card).initCapacity(alloc, 10)
        };
    }

    pub fn de_init(self: *Stack, alloc: std.mem.Allocator) void {
        self.cards.deinit(alloc);
    }

    pub fn add_card(self: *Stack, card: Card, alloc: std.mem.Allocator) !void {
        const index = @as(f32, @floatFromInt(self.cards.items.len));
        var new_card = card;
        new_card.rect_world = .{
            .x = self.position.x,
            .y = self.position.y + (index * 30),
            .width = global.CARD_WIDTH * global.CARD_SCALE_FACTOR,
            .height = global.CARD_HEIGHT * global.CARD_SCALE_FACTOR
        };

        // if (self.cards.items.len > 0) {
        //     self.cards.items[self.cards.items.len - 1].hidden = true;
        //     self.cards.items[self.cards.items.len - 1].can_move = false;
        //     new_card.hidden = false;
        //     new_card.can_move = true;
        // }

        try self.cards.append(alloc, new_card);
    }

    pub fn draw(self: *Stack) void {
        for(self.cards.items) |*card| {
            card.draw();
        }
    }

    // Get 1 or more cards from a stack
    pub fn get_selected_cards(
        self: *Stack, 
        mouse_position: rl.Vector2, 
        alloc: std.mem.Allocator, 
        buffer: *std.ArrayList(Card)
    ) !void {

        var clicked_card_index: ?usize = null;

        for (self.cards.items, 0..) |*card, i| {
            if(card.isClicked(mouse_position)) {
                clicked_card_index = i;
            }
        }

        if (clicked_card_index == null) {
            return;
        }

        var last_index = self.cards.items.len;

        while (last_index > clicked_card_index.?) {
            try buffer.insert(alloc, 0, self.cards.pop().?);
            last_index -= 1;
        }
    }
};

