# T-shirt shop

# T-shirt shop costs

(12 * 5) + (3 * 12)
(12 * 7) + (3 * 12)

# Poster costs

perimeter = (420 + 594) * 2
0.10 * (perimeter)

# Forgetting parenthesis

# bad-perimeter = 420 + 594 * 2
# 0.10 * bad-perimeter >>> results in error

# String surprises

"Designs for everyone!"

"Designs for everyone!

"Designs for everyone!"

"red" + "blue"

1 + "blue" # Needs to be with two numbers or two strings

# Making a traffic light

base = rectangle(40, 100, "solid", "black")
green-circle = circle(15, "solid", "light green")
yellow-circle = circle(15, "solid", "yellow")
red-circle = circle(15, "solid", "red")

yellow-green = above(yellow-circle, green-circle)
red-yellow-green = above(red-circle, yellow-green)

post = rectangle(15, 150, "solid", "grey")
post-base = below(post, base)

picture-frame = empty-scene(300, 300)
place-image(red-yellow-green, 150, 76, place-image(post-base, 150, 150, picture-frame))

# Broken code hunt

# Goal: A rectangle with width 50 and height 20, solid black
# rectangle(50, "solid", 20, "black")

rectangle(50, 20, "solid", "black")

# Goal: Fix the circle
# circle(30, solid, "red")

circle(30, "solid", "red")

# Scottish Flag
#|
overlay(
  underlay-align("middle", "middle", 
    rotate(45, rectangle(20, 3, "solid", "white")),
    (rotate(315, rectangle(20, 3, "solid", "white"))), 
    rectangle(20, 3, "solid", "dark-blue")))
|#
white-bar = rectangle(250, 30, "solid", "white")
white-x = underlay-align("middle", "middle", 
  rotate(45, white-bar), (rotate(315, white-bar)))

main-flag = overlay(white-x,
  rectangle(200, 150, "solid", "dark-blue"))

picture-frame = empty-scene(200, 150)
place-image(main-flag, 100, 75, picture-frame)

# Shield design

top = rotate(45, rectangle(200, 200, "solid", "blue"))

bottom = ellipse(200, 250, "solid", "blue")

shield-base = overlay(top, bottom)

fake-circle = ellipse(100, 250, "outline", "white")
fc-two = rotate(90, fake-circle)
design = overlay(fc-two, fake-circle)

full-shield = overlay(design, shield-base)

overlay(text("Wonder Woman!", 30, "white"), full-shield)
