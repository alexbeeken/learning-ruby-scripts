require 'csv'
require 'io/console'

# Load data from the CSV
data = []
CSV.foreach("filesys.csv", headers: true) do |row|
  data << { directory: row['Directory'], description: row['Description'] }
end

score = 0
asked_indices = []
total_questions = data.length

puts "--- Linux Filesystem Quiz ---"
puts "Press 't' for True or 'f' for False. No need to hit Enter."
puts "-----------------------------"

# Loop until all unique concepts have been correctly identified
while asked_indices.length < total_questions
  # Pick a random index that hasn't been "solved" yet
  idx = (0...total_questions).to_a.reject { |i| asked_indices.include?(i) }.sample
  
  # 50% chance to show the correct pair, 50% to show a mismatch
  is_correct_pair = [true, false].sample
  
  current_dir = data[idx][:directory]
  if is_correct_pair
    current_desc = data[idx][:description]
  else
    # Pick a random description from a different entry
    wrong_idx = (0...total_questions).to_a.reject { |i| i == idx }.sample
    current_desc = data[wrong_idx][:description]
  end

  puts "\n[#{asked_indices.length + 1}/#{total_questions}] Concept: #{current_dir}"
  puts "Description: #{current_desc}"
  print "True or False? (t/f): "

  # Read a single character from stdin
  input = STDIN.getch.downcase
  puts input # Echo the character

  if (input == 't' && is_correct_pair) || (input == 'f' && !is_correct_pair)
    puts "✅ CORRECT!"
    # If the user correctly identified the pair (and it was the right one), 
    # we mark it as "asked already" so we move to the next concept.
    if is_correct_pair
      asked_indices << idx
      score += 1
      puts "Concept mastered!"
    end
  else
    puts "❌ WRONG!"
  end
end

puts "\n-----------------------------"
puts "Quiz Complete! Mastered all #{total_questions} concepts."
puts "Final Score: #{score}"
