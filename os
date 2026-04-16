import turtle
import math
import time
import sys

# --- Global Control Flags ---
is_paused = False

def toggle_pause():
    """Toggles the animation between play and pause."""
    global is_paused
    is_paused = not is_paused

def stop_anim():
    """Immediately stops the animation and closes the window."""
    print("Animation stopped by user.")
    turtle.bye()
    sys.exit(0)

def check_controls():
    """Halts the drawing loop if paused."""
    while is_paused:
        time.sleep(0.1)
        screen.update()

# --- Helper Functions ---
def draw_box(t, x, y, width, height, text, fill_color):
    """Draws a rectangular node with centered text."""
    check_controls()
    t.penup()
    t.goto(x - width/2, y + height/2)
    t.pendown()
    t.fillcolor(fill_color)
    t.begin_fill()
    
    for _ in range(2):
        check_controls() # Check for pause mid-drawing
        t.forward(width)
        t.right(90)
        t.forward(height)
        t.right(90)
    t.end_fill()
    
    t.penup()
    t.goto(x, y - 5)
    t.color("black")
    t.write(text, align="center", font=("Arial", 10, "bold"))

def draw_connection(t, x1, y1, x2, y2, color="black", dashed=False, arrow=False):
    """Draws a line between two coordinates."""
    check_controls()
    t.penup()
    t.goto(x1, y1)
    t.pendown()
    t.color(color)
    t.pensize(2 if not dashed else 3)
    
    if dashed:
        dist = math.sqrt((x2 - x1)**2 + (y2 - y1)**2)
        angle = math.degrees(math.atan2(y2 - y1, x2 - x1))
        t.setheading(angle)
        
        dash_length = 15
        for _ in range(int(dist / dash_length)):
            check_controls() # Check for pause during dashed line
            t.pendown()
            t.forward(dash_length / 2)
            t.penup()
            t.forward(dash_length / 2)
        t.goto(x2, y2)
    else:
        t.goto(x2, y2)

    if arrow:
        check_controls()
        t.setheading(math.degrees(math.atan2(y2 - y1, x2 - x1)))
        t.pendown()
        t.right(150)
        t.forward(15)
        t.backward(15)
        t.left(300)
        t.forward(15)
        t.setheading(0)

# --- Main Setup ---
screen = turtle.Screen()
screen.title("File System Mounting Visualization")
screen.bgcolor("#f0f4f8")
screen.setup(width=1000, height=600)

# Key Bindings for Play/Stop
screen.listen()
screen.onkey(toggle_pause, "space")
screen.onkey(stop_anim, "Escape")

t = turtle.Turtle()
t.speed(3)
t.hideturtle()

# Display Controls on Screen
controls_t = turtle.Turtle()
controls_t.hideturtle()
controls_t.penup()
controls_t.goto(0, -280)
controls_t.color("gray")
controls_t.write("CONTROLS: Press [SPACE] to Play/Pause  |  Press [ESC] to Stop", align="center", font=("Arial", 10, "bold"))

# Define Box Dimensions
B_WIDTH = 100
B_HEIGHT = 40

try:
    # --- Phase 1: Draw Host File System ---
    check_controls()
    t.penup()
    t.goto(0, 250)
    t.write("Host File System vs. External File System", align="center", font=("Arial", 16, "bold", "underline"))

    root_x, root_y = -200, 180
    home_x, home_y = -350, 80
    usr_x, usr_y = -200, 80
    mnt_x, mnt_y = -50, 80

    draw_connection(t, root_x, root_y - B_HEIGHT/2, home_x, home_y + B_HEIGHT/2)
    draw_connection(t, root_x, root_y - B_HEIGHT/2, usr_x, usr_y + B_HEIGHT/2)
    draw_connection(t, root_x, root_y - B_HEIGHT/2, mnt_x, mnt_y + B_HEIGHT/2)

    draw_box(t, root_x, root_y, B_WIDTH, B_HEIGHT, "/ (Root)", "lightblue")
    draw_box(t, home_x, home_y, B_WIDTH, B_HEIGHT, "/home", "lightgray")
    draw_box(t, usr_x, usr_y, B_WIDTH, B_HEIGHT, "/usr", "lightgray")
    draw_box(t, mnt_x, mnt_y, B_WIDTH, B_HEIGHT, "/mnt", "lightgreen")

    # --- Phase 2: Draw External File System ---
    usb_x, usb_y = 300, 80
    docs_x, docs_y = 200, -20
    media_x, media_y = 400, -20

    draw_connection(t, usb_x, usb_y - B_HEIGHT/2, docs_x, docs_y + B_HEIGHT/2)
    draw_connection(t, usb_x, usb_y - B_HEIGHT/2, media_x, media_y + B_HEIGHT/2)

    draw_box(t, usb_x, usb_y, B_WIDTH, B_HEIGHT, "USB_Root", "lightpink")
    draw_box(t, docs_x, docs_y, B_WIDTH, B_HEIGHT, "docs/", "lightgray")
    draw_box(t, media_x, media_y, B_WIDTH, B_HEIGHT, "media/", "lightgray")

    # --- Phase 3: The Mount Operation ---
    check_controls()
    time.sleep(1)
    
    t.penup()
    t.goto(125, 120)
    t.color("red")
    t.write("Mounting Process Initiated...", align="center", font=("Arial", 12, "italic"))

    draw_connection(t, mnt_x + B_WIDTH/2, mnt_y, usb_x - B_WIDTH/2, usb_y, color="red", dashed=True, arrow=True)

    check_controls()
    t.penup()
    t.goto(125, 40)
    t.color("darkgreen")
    t.write("Mounted!\nUSB_Root is now accessed via /mnt", align="center", font=("Arial", 11, "bold"))

    turtle.done()

except turtle.Terminator:
    # Catches the error thrown when the window is destroyed mid-draw via the ESC key
    pass
