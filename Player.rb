class Player

  def initialize()
  end

  def guess_code(w, code_length, colours, colour_amount)
    guess = []
    current_selection = 0
    amount_chosen = 0 # to display the choices on the next line
    
    w.setpos(w.cury + 1, 0)
    w.addstr("↓Your selection")
    w.setpos(w.cury - 1, 0)

    code_length.times do
      chosen = false
      until chosen do
        case w.getch
        when Curses::Key::LEFT, "a", "h"
          unless w.curx - 1 < 0
            current_selection -= 1
            w.setpos(w.cury, w.curx - 1)
            w.refresh
          end
        when Curses::Key::RIGHT, "d", "l"
          unless w.curx + 1 > colour_amount - 1
            current_selection += 1
            w.setpos(w.cury, w.curx + 1)
            w.refresh
          end
        when Curses::Key::ENTER, "\n".ord, " "
          #choose the color on current cursor position
          chosen = true
          guess.push(colours[current_selection])
          tmpx = w.curx
          tmpy = w.cury
          w.setpos(w.cury + 2, amount_chosen) # go 2 lines down in order to print the choice there
          w.attron(Curses.color_pair(current_selection + 1))
          w.addstr("■")
          w.attroff(Curses.color_pair(current_selection + 1))
          w.setpos(tmpy, tmpx) # return cursor to the previous position
          amount_chosen += 1
          w.refresh
        end
      end
    end
    w.setpos(w.cury + 3, 0)
    w.refresh
    guess
  end

end
