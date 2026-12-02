require "yaml"

namespace :gamezone do
  desc "Відновити фото товарів після скидання тимчасового диска (Render Free)"
  task reattach_images: :environment do
    manifest = YAML.load_file(Rails.root.join("db/seed_images/manifest.yml"))
    repaired = 0

    Product.find_each do |product|
      files = Array(manifest[product.name])
      next if files.empty?

      # Перевіряємо, чи файл у Active Storage ще існує фізично
      missing = product.images.blobs.reject { |blob| ActiveStorage::Blob.service.exist?(blob.key) }
      next if missing.empty?

      # delete_all (не destroy_all): файл уже відсутній, purge може зламатися
      blob_ids = missing.map(&:id)
      product.images_attachments.where(blob_id: blob_ids).delete_all
      ActiveStorage::Blob.where(id: blob_ids).delete_all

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
