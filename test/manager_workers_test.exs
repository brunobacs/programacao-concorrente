defmodule ManagerWorkersTest do
  use ExUnit.Case
  doctest ManagerWorkers

  test "greets the world" do
    assert ManagerWorkers.hello() == :world
  end
end
