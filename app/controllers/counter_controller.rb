# frozen_string_literal: true

# A shared Redis counter (Kredis) whose value is pushed to every open page over Turbo Streams.
class CounterController < ApplicationController
  before_action :counter

  def show; end

  def increment
    counter.increment
    broadcast_counter
    head :no_content
  end

  def decrement
    counter.decrement
    broadcast_counter
    head :no_content
  end

  private

  def counter
    @counter ||= Kredis.counter 'mycounter'
  end

  def broadcast_counter
    Turbo::StreamsChannel.broadcast_update_to('counter_stream', target: 'counter', html: counter.value)
  end
end
