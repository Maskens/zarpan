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

    var camera_position = rl.Vector2.init(global.screenWidth / 2, global.screenHeight / 2);

    var camera: rl.Camera2D = .{ 
        .target = .{ .x = camera_position.x, .y = camera_position.y },
        .offset = rl.Vector2.init(global.screenWidth / 2, global.screenHeight / 2),
        .rotation = 0.0,
        .zoom = 1.0
    };

    rl.setTargetFPS(60);

    // Shuffle the cards
    var prng: std.Random.DefaultPrng = .init(1125953);
    const rand = prng.random();

    std.Random.shuffle(rand, Card, cards.items);

    // Init board
    var board = try Board.init(init.gpa, cards);
    defer board.de_init(init.gpa);

    var screen_w: f32 = undefined;
    var screen_h: f32 = undefined;

    while (!rl.windowShouldClose()) {
        screen_w = @floatFromInt(rl.getScreenWidth());
        screen_h = @floatFromInt(rl.getScreenHeight());
        const card_width = screen_w * 0.1;
        const card_height = card_width * 1.5;
        global.CARD_WIDTH = card_width;
        global.CARD_HEIGHT = card_height;

        // Handle input
        if (rl.isKeyDown(.left)) {
            camera_position.x -= CAMERA_SPEED;
        }
        else if (rl.isKeyDown(.right)) { 
            camera_position.x += CAMERA_SPEED;
        }
        else if (rl.isKeyDown(.down)) {
            camera_position.y += CAMERA_SPEED;
        }
        else if (rl.isKeyDown(.up)) { 
            camera_position.y -= CAMERA_SPEED;
        }

        if (rl.isMouseButtonDown(rl.MouseButton.left)) {
            // Log.log("Mouse clicked, x=%f, y=%f", .{mouse_position.x, mouse_position.y});
            try board.get_selected_cards(init.gpa);
        }
        //drag.handle_drag_and_drop(cards);

        // Update
        camera.target = .{ .x = camera_position.x, .y = camera_position.y };
        camera.zoom += rl.getMouseWheelMove() * 0.05;

        // Draw 
        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(.black);

        rl.beginMode2D(camera);

        board.draw();

        rl.endMode2D();
    }
}
