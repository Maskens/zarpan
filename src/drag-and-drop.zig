const std = @import("std");
const rl = @import("raylib");
const Card = @import("Card.zig").Card;
const Log = @import("Log.zig");

// ** Drag state machines vars
const DRAG_STATE = enum {
    noop,
    drag
};

var drag_state = DRAG_STATE.noop;

var mouse_position: rl.Vector2 = undefined;
var mouse_offset: rl.Vector2 = undefined;
var init_card_position: rl.Rectangle = undefined;

var active_card: ?*Card = null;

pub fn handle_drag_and_drop(cards: std.ArrayList(Card)) void {
    mouse_position = rl.getMousePosition();

    switch (drag_state) {
        .noop => {
            if (rl.isMouseButtonDown(rl.MouseButton.left)) {
                Log.log("Mouse clicked, x=%f, y=%f", .{mouse_position.x, mouse_position.y});
                active_card = getClickedCard(
                    mouse_position,
                    cards
                );

                if (active_card) |card| {
                    Log.log("Clicked card value %d", .{card.value});
                    mouse_offset = .{ 
                        .x = mouse_position.x - card.rect_world.x, 
                        .y = mouse_position.y - card.rect_world.y 
                    };
                    init_card_position = card.rect_world;
                    drag_state = DRAG_STATE.drag;
                }
            }
        },
        .drag => {
            if (rl.isMouseButtonReleased(rl.MouseButton.left)) {
                // Todo: Determine how to detect if dropping card on a new valid stack!
                active_card.?.rect_world = init_card_position;
                active_card = null;
                drag_state = DRAG_STATE.noop;
            }

            if (active_card) |card| {
                card.rect_world.x = mouse_position.x - mouse_offset.x;
                card.rect_world.y = mouse_position.y - mouse_offset.y;
            }
        },
    }
}

fn getClickedCard(clicked_pos: rl.Vector2, cards: std.ArrayList(Card)) ?*Card {
    for (cards.items) |*card| {
        if(card.isClicked(clicked_pos)) {
            return card;
        }
    }
    return null;
}
