#!/usr/bin/env ruby
# gzip older than 7 days and cleanup old log file older than 180 days

require 'zlib'
require 'fileutils'

LOG_DIR = "/var/log"
COMPRESS_AFTER_DAYS = 7
DELETE_AFTER_DAYS = 180
LOG_FILE = "/var/log/log_cleanup_activity.log"

def log(msg)
  File.open(LOG_FILE, "a") { |f| f.puts("#{Time.now} - #{msg}") }
end

#Compress Old log files

def compress_old_logs
  Dir.glob("#{LOG_DIR}/**/*").each do |file|
    next unless File.file?(file)
    next if file.end_with?(".gz")

    age_days = (Time.now - File.mtime(file)) / 86400

    if age_days > COMPRESS_AFTER_DAYS
      gz_file = "#{file}.gz"

      begin
        Zlib::GzipWriter.open(gz_file) do |gz|
          File.open(file, "rb") do |f|
            gz.write(f.read)
          end
        end

        File.delete(file)
        log("Compressed: #{file} → #{gz_file}")
      rescue => e
        log("ERROR compressing #{file}: #{e.message}")
      end
    end
  end
end

#Delete log logs (.gz) older than 180 days
def delete_old_gz
  Dir.glob("#{LOG_DIR}/**/*.gz").each do |file|
    age_days = (Time.now - File.mtime(file)) / 86400

    if age_days > DELETE_AFTER_DAYS
      begin
        File.delete(file)
        log("Deleted old gzip: #{file}")
      rescue => e
        log("ERROR deleting #{file}: #{e.message}")
      end
    end
  end
end

def main
  log("===== Log Cleanup Started =====")
  compress_old_logs
  delete_old_gz
  log("===== Log Cleanup Completed =====")
end

main
