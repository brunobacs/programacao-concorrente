defmodule ManagerWorkers.Problem do
  @doc "Define as tarefas que serão colocadas na bolsa inicialmente"
  @callback initial_tasks() :: [any()]

  @doc "Processa a tarefa. Pode retornar um resultado final, novas tarefas, ou apenas ok"
  @callback process(any()) :: {:result, any()} | {:new_tasks, [any()]} | :ok
end
