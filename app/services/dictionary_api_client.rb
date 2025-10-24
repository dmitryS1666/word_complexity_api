class DictionaryApiClient
  class NotFound < StandardError; end

  #TODO вынести в ENV
  BASE_URL = 'https://api.dictionaryapi.dev/api/v2/entries/en/'.freeze

  def initialize(timeout: 5, open_timeout: 2)
    @conn = Faraday.new do |f|
      f.options.timeout = timeout
      f.options.open_timeout = open_timeout
      f.response :follow_redirects
      f.adapter Faraday.default_adapter
    end
  end

  # definitions:, synonyms:, antonyms:
  def fetch_counts(word)
    url  = BASE_URL + ERB::Util.url_encode(word.to_s)
    resp = @conn.get(url)

    case resp.status
    when 200 then parse_counts(resp.body)
    when 404 then raise NotFound, "Word '#{word}' not found"
    else          raise "Dictionary API error: HTTP #{resp.status}"
    end
  end

  private

  def parse_counts(body)
    data =
      begin
        if defined?(Oj)
          # строгий парсинг, всегда строки-ключи
          Oj.load(body.to_s, mode: :strict)
        else
          JSON.parse(body.to_s)
        end
      rescue StandardError
        []
      end

    entries = data.is_a?(Array) ? data : data.is_a?(Hash) ? [data] : []

    defs = 0
    syns = 0
    ants = 0

    entries.each do |entry|
      meanings = Array(entry['meanings'])
      meanings.each do |meaning|
        syns += Array(meaning['synonyms']).compact.size
        ants += Array(meaning['antonyms']).compact.size

        defs_arr = Array(meaning['definitions'])
        defs += defs_arr.size

        defs_arr.each do |defn|
          syns += Array(defn['synonyms']).compact.size
          ants += Array(defn['antonyms']).compact.size
        end
      end
    end

    { definitions: defs, synonyms: syns, antonyms: ants }
  end
end
