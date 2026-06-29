class Computer
  def initialize()
  end

  def choose_code(colours, code_length, colour_amount)
    code = Array.new(code_length)
    random_max = colour_amount - 1
    code.map! {|_| colours[rand(random_max)]}
  end

end
