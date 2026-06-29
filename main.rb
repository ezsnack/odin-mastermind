require "curses"

require "./Player.rb"
require "./Computer.rb"


#set up variables
code_length = 4
code = Array.new(code_length)
colours = [Curses::COLOR_YELLOW, Curses::COLOR_RED, Curses::COLOR_CYAN, Curses::COLOR_BLUE, Curses::COLOR_GREEN, Curses::COLOR_MAGENTA]
colour_amount = colours.length 
rounds_max = 12
rounds_played = 0
black_pins = 0
white_pins = 0
game_over = false
lines_needed_per_round = 8 # for scrolling if needed
codemaker = Computer.new
codebreaker = Player.new

#set up curses
Curses.init_screen
Curses.start_color
Curses.noecho
Curses.cbreak
w = Curses::Window.new(0, 0, 0, 0) # fullscreen
w.keypad(true)
w.scrollok(true)
w.setpos(0, 0)
# initialize curses colour pairs for code colours
colours.each_with_index do |colour, i|
  Curses.init_pair(i + 1, colour, Curses::COLOR_BLACK) # colour pair 0 is the terminal default and cannot be used here, thus the + 1
end
# initialize colour pairs for black & white
black_index = colour_amount + 1
white_index = black_index + 1
Curses.init_pair(black_index, Curses::COLOR_BLACK, Curses::COLOR_WHITE)
Curses.init_pair(white_index, Curses::COLOR_WHITE, Curses::COLOR_BLACK)

# choose the code
code = codemaker.choose_code(colours, code_length, colour_amount)

# play round
until game_over do
  # scroll up if there is not enough space
  if w.cury >= w.maxy - lines_needed_per_round - 1
    w.scrl(lines_needed_per_round)
    w.setpos(w.cury - lines_needed_per_round, w.curx)
  end
  w.addstr("Round #{rounds_played + 1}")
  w.setpos(w.cury + 1, 0)
  w.addstr("Choose a colour")
  w.setpos(w.cury + 1, 0)
  colour_amount.times do |i|
    w.attron(Curses.color_pair(i + 1))
    w.addstr("■") # or: w.addch("■" | Curses.color_pair(i + 1))
    w.attroff(Curses.color_pair(i + 1))
  end
  w.setpos(w.cury + 1, 0)
  colour_amount.times {w.addch("^")}
  w.setpos(w.cury + 1, 0)
  w.refresh
  guess = codebreaker.guess_code(w, code_length, colours, colour_amount)
  # check guess
  white_pins = 0
  black_pins = 0
  tmpcode = Array.new()
  tmpguess = Array.new()
  guess.each_with_index do |current, i|
    if current == code[i]
      black_pins += 1
    else
      tmpcode.push(code[i])
      tmpguess.push(current)
    end
  end
  t = tmpguess.tally
  tmpcode.tally.each_pair do |k, v|
    if t[k] # no need to check for 0 here
      white_pins += (t[k] > v ? v : t[k])
    end
  end
  # display black pins
  w.attron(Curses.color_pair(black_index))
  black_pins.times {w.addstr("●")}
  w.attroff(Curses.color_pair(black_index))
  # display white pins
  w.attron(Curses.color_pair(white_index))
  white_pins.times {w.addstr("●")}
  w.attroff(Curses.color_pair(white_index))
  w.setpos(w.cury + 1, 0)
  rounds_played += 1
  if black_pins == code_length
    game_over = true
    w.addstr("YOU WIN")
  elsif rounds_played == rounds_max
    game_over = true
    w.addstr("YOU LOSE")
  end
  w.refresh
end

# end game
w.setpos(w.cury + 1, 0)
w.addstr("Press ENTER or SPACE to exit")
w.refresh
loop do
  case w.getch
  when Curses::Key::ENTER, "\n".ord, " "
    w.close
    Curses.close_screen
    break
  end
end
