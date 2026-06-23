defmodule ManagerWorkers.Worker do
  def start_link(id) do
    Task.start_link(fn -> work(id) end)
  end

  defp work(id) do
    # 1. Pede uma tarefa ao Manager
    case ManagerWorkers.Manager.get_task() do
      {:task, task} ->
        IO.puts("Worker #{id} processando a tarefa: #{task}")

        # 2. Lógica de processamento (Aqui o worker realiza o trabalho pesado)
        # Simulando um tempo de cálculo:
        :timer.sleep(Enum.random(500..1500))
        resultado = task * 2

        # 3. Deposita o resultado de volta no Manager
        ManagerWorkers.Manager.put_result({task, resultado})

        # 4. Busca a próxima tarefa iterativamente
        work(id)

      :empty ->
        # Fim das tarefas
        IO.puts("Worker #{id} encerrando. Bolsa de tarefas vazia.")
        :ok
    end
  end
end
