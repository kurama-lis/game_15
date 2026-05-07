class RemoveDuplicateNicknames < ActiveRecord::Migration[7.0]
  def up
    # Находим дублирующиеся nickname (кроме NULL)
    duplicates = User.select(:nickname)
                     .where.not(nickname: nil)
                     .group(:nickname)
                     .having("COUNT(*) > 1")
                     .pluck(:nickname)

    duplicates.each do |duplicate_nickname|
      # Находим всех пользователей с таким nickname
      users = User.where(nickname: duplicate_nickname).order(:id)
      # Оставляем первого, остальным сбрасываем nickname в NULL
      users.offset(1).each do |user|
        user.update_column(:nickname, nil)
      end
    end

    # Теперь можно добавить уникальный индекс
    add_index :users, :nickname, unique: true
  end

  def down
    remove_index :users, :nickname
  end
end