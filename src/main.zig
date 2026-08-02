const std = @import("std");
const rl = @import("raylib");
const card_utils = @import("Card.zig");
const Card = card_utils.Card;
const drag = @import("drag-and-drop.zig");
const global = @import("glob.zig");
const Stack = @import("Stack.zig");
const Board = @import("Board.zig").Board;
const Log = @import("Log.zig");

const CAMERA_SPEED = 10.0;

pub fn main(init: std.process.Init) !void {
    var cards = try std.ArrayList(Card).initCapacity(init.gpa, 10);
    defer cards.deinit(init.gpa);

    rl.setConfigFlags(
        .{
            .window_resizable = true,
        }
    );
    rl.initWindow(global.screenWidth, global.screenHeight, "A window!");
    defer rl.closeWindow();

    // Load assets, Todo: Fix error handling here
    const card_sprite_sheet = try rl.loadImage("resources/classic_13x4x560x780.png");
    const cards_texture = try rl.loadTextureFromImage(card_sprite_sheet);
                
    rl.setTextureFilter(cards_texture, rl.TextureFilter.bilinear);
    defer rl.unloadImage(card_sprite_sheet);
    defer rl.unloadTexture(cards_texture);

    // Setup cards offset values on sprite sheet
    try card_utils.setup_cards(&cards, init.gpa, &cards_texture);

    rl.setTargetFPS(60);

    // Shuffle the cards
    var prng: std.Random.DefaultPrng = .init(1125953);
    const rand = prng.random();

    std.Random.shuffle(rand, Card, cards.items);

    // Init board
    var board = try Board.init(init.gpa, cards);
    defer board.de_init(init.gpa);

    while (!rl.windowShouldClose()) {
        // Update
        try board.get_selected_cards(init.gpa);
        //drag.handle_drag_and_drop(cards);

        // Draw 
        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(.black);

        board.draw();
    }
}
