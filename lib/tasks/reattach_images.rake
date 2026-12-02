require "yaml"

namespace :gamezone do
  desc "Відновити фото товарів після скидання тимчасового диска (Render Free)"
  task reattach_images: :environment do
    manifest = YAML.load_file(Rails.root.join("db/seed_images/manifest.yml"))
    repaired = 0

    Product.find_each do |product|
      files = Array(manifest[product.name])
      next if files.empty?

      # Якщо хоча б один файл на місці — товар уже нормальний, нічого не чіпаємо
      has_file = product.images.blobs.any? { |blob| ActiveStorage::Blob.service.exist?(blob.key) }
      next if has_file

      # Видаляємо всі посилання на зниклі файли. Blob-рядки лишаємо сиротами —
      # так ми не ламаємо зовнішні ключі (fk_rails_c3b3935057).
      # Прямий SQL-запит, щоб не залежати від кешу асоціації
      ActiveStorage::Attachment.where(record_type: "Product", record_id: product.id, name: "images").delete_all
      product.reload  # скинути кеш асоціації, інакше старі attachment можуть повернутися

      files.each do |filename|
        path = Rails.root.join("db/seed_images", filename)
        next unless File.exist?(path)

        File.open(path, "rb") do |io|
          product.images.attach(io: io, filename: filename, content_type: "image/jpeg")
        end
      end

      repaired += 1
    end

    puts "GameZone: відновлено фото для #{repaired} товарів"
  end
end
