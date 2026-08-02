const std = @import("std");
const rl = @import("raylib");
const global = @import("glob.zig");

pub const Card = struct {
    texture_offset: rl.Rectangle,
    type: CardType,
    value: i32,
    hidden: bool = true,
    sprite_sheet: *const rl.Texture2D,
    rect_world: rl.Rectangle,
    position: rl.Vector2,
    can_move: bool,

    pub const CardType = enum {
        spades,
        diamonds,
        clubs,
        hearts
    };

    pub fn draw(self: *Card) void {
        if (!self.hidden) {
            rl.drawTexturePro(
                self.sprite_sheet.*, 
                self.texture_offset, 
                self.rect_world, 
                .{.x = 0, .y = 0}, 
                0.0, 
                .white
            );
            const card_border_thickness = global.CARD_WIDTH * 0.01;
            rl.drawRectangleLinesEx(self.rect_world, card_border_thickness, .black);
        } else {
            rl.drawRectangleRec(self.rect_world, .blue);
            rl.drawRectangleLinesEx(self.rect_world, 5, .white);
            const border: rl.Rectangle = .{
                .x = self.rect_world.x + 5,
                .y = self.rect_world.y + 5,
                .width = (self.rect_world.width - 10),
                .height = (self.rect_world.height - 1)
            };
            rl.drawRectangleLinesEx(border, 2, .green);
        }
    }

    pub fn draw2(self: *Card, pos: rl.Vector2) void {
        if (!self.hidden) {
            const card_rect: rl.Rectangle = .{ .x = pos.x, .y = pos.y, .width = global.CARD_WIDTH, .height = global.CARD_HEIGHT };
            rl.drawTexturePro(
                self.sprite_sheet.*, 
                self.texture_offset, 
                card_rect,
                .{ .x = 0, .y = 0}, 
                0.0, 
                .white
            );
            const card_border_thickness = global.CARD_WIDTH * 0.01;
            rl.drawRectangleLinesEx(card_rect, card_border_thickness, .black);
        }     
    }

    pub fn isClicked(self: *Card, clicked_pos: rl.Vector2) bool {
        const left: f32 = self.rect_world.x;
        const top: f32 = self.rect_world.y;
        const bottom = top + self.rect_world.height;
        const right = left + self.rect_world.width;

        if ((clicked_pos.x < right and clicked_pos.x > left)
            and (clicked_pos.y < bottom and clicked_pos.y > top)) {
            return true;
        }

        return false;
    }
};

// Calculate sprite sheet coordinates, value and type for each card
pub fn setup_cards(cards: *std.ArrayList(Card), gpa: std.mem.Allocator, cards_sprite_sheet: *const rl.Texture2D) !void {
    for(0..52) |i| {
        const i_float = @as(f32, @floatFromInt(i));
        const x_index: f32 = @mod(i_float, global.SPRITE_SHEET_WIDTH);
        
        const x_coord = x_index * global.SPRITE_SHEET_CARD_WIDTH;
        const y_index = @divTrunc(i_float, global.SPRITE_SHEET_WIDTH);
        const y_coord = y_index * global.SPRITE_SHEET_CARD_HEIGHT;

        const card: Card = .{
            .sprite_sheet = cards_sprite_sheet,
            .texture_offset = .{ 
                .x = 0 + x_coord, 
                .y = 0 + y_coord, 
                .width = global.SPRITE_SHEET_CARD_WIDTH, 
                .height = global.SPRITE_SHEET_CARD_HEIGHT
            },
            .type = getCardType(@as(i32, @trunc(y_index))),
            .value = @as(i32, @trunc(x_index + 1)),
            .position = .{ .x = 0, .y = 0 },
            .hidden = false,
            .rect_world = undefined,
            .can_move = false
        };

        try cards.append(gpa, card);
    }
}

fn getCardType(y_index: i32) Card.CardType {
    return switch (y_index) {
        0 => Card.CardType.clubs,
        1 => Card.CardType.diamonds,
        2 => Card.CardType.hearts,
        3 => Card.CardType.spades,
        else => Card.CardType.clubs
    };
}
