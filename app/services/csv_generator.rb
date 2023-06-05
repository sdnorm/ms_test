# This service generates a CSV string to send as a downloadable CSV file
class CsvGenerator
  def initialize(headers, collection)
    @headers = headers
    @collection = collection
  end

  attr_accessor :headers, :collection

  def generate
    CSV.generate(headers: true) do |csv|
      csv << headers
      collection.each { |item|
        @item = item
        csv << parse_data
      }
    end
  end

  private

  def parse_data
    DataParser.new(@item).parse
  end

  class DataParser < Struct.new(:data)
    def parse
      if data.is_a? BigDecimal
        data.to_i
      elsif data.is_a? ActiveSupport::TimeWithZone
        data.strftime("%B %d, %Y")
      else
        data
      end
    end
  end
end
