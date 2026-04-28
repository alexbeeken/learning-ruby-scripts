require 'csv'

# ANSI Color Codes
GRAY = "\e[90m"
RESET = "\e[0m"

# 1. Load data from the CSV
unless File.exist?("filesys.csv")
  puts "Error: filesys.csv not found."
  exit
end

all_data = []
CSV.foreach("filesys.csv", headers: true) do |row|
  all_data << { concept: row['Directory'], description: row['Description'] }
end

all_data.shuffle!
chunks = all_data.each_slice(5).to_a

puts "--- Linux Filesystem Matching Game (Visual Mode) ---"
puts "Match Numbers to Letters. Matched items will turn gray."
puts "----------------------------------------------------"

chunks.each_with_index do |current_chunk, chunk_index|
  concepts = {}
  descriptions = {}
  matched_concepts = []
  matched_descriptions = []
  
  current_chunk.map { |d| d[:concept] }.shuffle.each_with_index { |c, i| concepts[i + 1] = c }
  current_chunk.map { |d| d[:description] }.shuffle.each_with_index { |desc, i| descriptions[('a'.ord + i).chr] = desc }

  while matched_concepts.length < concepts.length
    puts "\n[STAGE #{chunk_index + 1}/#{chunks.length}]"
    puts "CONCEPTS:".ljust(25) + "DESCRIPTIONS:"

    c_keys = concepts.keys.sort
    d_keys = descriptions.keys.sort

    c_keys.each_with_index do |c_id, i|
      d_id = d_keys[i]
      
      # 1. Build plain text versions to calculate true visual length
      c_plain = "#{c_id}. #{concepts[c_id]}"
      
      d_text = descriptions[d_id]
      d_truncated = d_text.length > 70 ? d_text[0..67] + '...' : d_text
      d_plain = "#{d_id}) #{d_truncated}"

      # 2. Calculate exact spaces needed based on plain text
      padding_needed = 25 - c_plain.length
      padding_needed = 1 if padding_needed < 1 # Ensure at least 1 space
      spaces = " " * padding_needed

      # 3. Apply color only to the text part if matched
      c_display = matched_concepts.include?(c_id) ? "#{GRAY}#{c_plain}#{RESET}" : c_plain
      d_display = matched_descriptions.include?(d_id) ? "#{GRAY}#{d_plain}#{RESET}" : d_plain
      
      # 4. Print with fixed spacing
      puts c_display + spaces + d_display
    end

    print "\nMatch: "
    input = gets.chomp.downcase
    exit if input == 'q'

    num_match = input.scan(/\d+/).first&.to_i
    let_match = input.scan(/[a-z]/).first

    if num_match && let_match && concepts.key?(num_match) && descriptions.key?(let_match)
      if matched_concepts.include?(num_match) || matched_descriptions.include?(let_match)
        puts "\n⚠️ Already matched!"
      else
        selected_concept = concepts[num_match]
        selected_desc = descriptions[let_match]
        actual_entry = current_chunk.find { |d| d[:concept] == selected_concept }
        
        if actual_entry[:description] == selected_desc
          puts "\n✅ CORRECT!"
          matched_concepts << num_match
          matched_descriptions << let_match
        else
          puts "\n❌ WRONG!"
        end
      end
    else
      puts "\n⚠️ Invalid input."
    end
    puts "-" * 60
  end

  puts "\n🌟 STAGE COMPLETE!"
  gets unless chunk_index == chunks.length - 1
end

puts "\n🏆 Done! You've mastered the Linux Filesystem Hierarchy."
