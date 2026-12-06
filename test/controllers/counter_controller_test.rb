# frozen_string_literal: true

require 'test_helper'

class CounterControllerTest < ActionDispatch::IntegrationTest
  include ActionCable::TestHelper

  setup { Kredis.counter('mycounter').reset }

  test 'show renders the current value and subscribes to the counter stream' do
    get counter_url

    assert_response :success
    assert_select '#counter', '0'
    assert_select 'turbo-cable-stream-source'
  end

  test 'increment adds one and broadcasts the new value' do
    assert_broadcasts('counter_stream', 1) { post increment_url }

    assert_response :no_content
    assert_equal 1, Kredis.counter('mycounter').value
    assert_includes last_broadcast, '<turbo-stream action="update" target="counter"><template>1</template>'
  end

  test 'decrement subtracts one and broadcasts the new value' do
    post increment_url
    post increment_url
    post decrement_url

    assert_response :no_content
    assert_equal 1, Kredis.counter('mycounter').value
    assert_includes last_broadcast, '<template>1</template>'
  end

  test 'show reflects the stored value' do
    3.times { post increment_url }

    get counter_url

    assert_select '#counter', '3'
  end

  private

  def last_broadcast
    ActiveSupport::JSON.decode(broadcasts('counter_stream').last)
  end
end
