# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
# Tạo admin user
admin = User.create!(
  username: 'admin',
  email: 'admin@example.com',
  password: 'password123',
  role: 'admin'
)

# Tạo người dùng thường
user1 = User.create!(
  username: 'user1',
  email: 'user1@example.com',
  password: 'password123'
)

user2 = User.create!(
  username: 'user2',
  email: 'user2@example.com',
  password: 'password123'
)

# Tạo categories
categories = [
  'Lập trình',
  'Cơ sở dữ liệu',
  'Mạng máy tính',
  'Trí tuệ nhân tạo',
  'Khoa học dữ liệu',
  'An toàn thông tin',
  'Phát triển web',
  'Phát triển ứng dụng di động'
].map do |name|
  Category.create!(name: name)
end

# Tạo tags
tags = [
  'Python',
  'Java',
  'JavaScript',
  'Ruby',
  'PHP',
  'SQL',
  'HTML/CSS',
  'React',
  'Vue.js',
  'Angular',
  'Ruby on Rails',
  'Node.js',
  'Machine Learning',
  'Deep Learning'
].map do |name|
  Tag.create!(name: name)
end

# Tạo câu hỏi và câu trả lời
5.times do |i|
  question = Question.create!(
    title: "Câu hỏi mẫu ##{i+1}",
    content: "Đây là nội dung chi tiết của câu hỏi mẫu số #{i+1}. Nội dung này chỉ dùng để minh họa và kiểm tra chức năng.",
    user: [admin, user1, user2].sample
  )
  
  # Gắn tags cho câu hỏi
  rand(1..3).times do
    question.taggings.create!(tag: tags.sample)
  end
  
  # Tạo câu trả lời cho câu hỏi
  rand(0..3).times do |j|
    answer = Answer.create!(
      content: "Đây là câu trả lời số #{j+1} cho câu hỏi '#{question.title}'. Nội dung trả lời này chỉ dùng để minh họa và kiểm tra chức năng.",
      question: question,
      user: [admin, user1, user2].sample
    )
    
    # Đánh dấu một câu trả lời là tốt nhất (nếu có)
    if j == 0 && rand < 0.7
      answer.update(is_best: true)
    end
    
    # Tạo bình luận cho câu trả lời
    if rand < 0.5
      comment = Comment.create!(
        content: "Đây là bình luận cho câu trả lời này.",
        user: [admin, user1, user2].sample,
        commentable: answer
      )
      
      # Tạo phản hồi cho bình luận
      if rand < 0.3
        Comment.create!(
          content: "Đây là phản hồi cho bình luận trên.",
          user: [admin, user1, user2].sample,
          commentable: answer,
          parent_id: comment.id
        )
      end
    end
  end
  
  # Tạo bình luận cho câu hỏi
  if rand < 0.7
    Comment.create!(
      content: "Đây là bình luận cho câu hỏi này.",
      user: [admin, user1, user2].sample,
      commentable: question
    )
  end
end

# Thông báo hoàn thành
puts "Dữ liệu mẫu đã được tạo thành công!"
puts "Admin user: admin@example.com / password123"
puts "Người dùng thường: user1@example.com / password123"
puts "Người dùng thường: user2@example.com / password123"