defmodule ManagerWorkers do
  def run do
    # Define a bolsa de tarefas inicial (ex: calcular o dobro dos números de 1 a 10)
    tarefas = Enum.to_list(1..10)
    IO.puts("Iniciando o Manager com as tarefas: #{inspect(tarefas)}")

    # Inicia o processo do Manager
    {:ok, _manager_pid} = ManagerWorkers.Manager.start_link(tarefas)

    # Define o número de Workers (ex: 3)
    num_workers = 3
    IO.puts("Iniciando #{num_workers} Workers em paralelo...\n")

    # Inicia os Workers dinamicamente e guarda os seus PIDs
    workers =
      Enum.map(1..num_workers, fn id ->
        {:ok, pid} = ManagerWorkers.Worker.start_link(id)
        pid
      end)

    # Aguarda até que todos os workers terminem sua execução
    # (Em uma aplicação real de OTP, usaríamos um Task.await_many ou Supervisor)
    Enum.each(workers, fn pid ->
      ref = Process.monitor(pid)
      receive do
        {:DOWN, ^ref, :process, ^pid, _reason} -> :ok
      end
    end)

    # Exibe os resultados consolidados pelo Manager
    resultados = ManagerWorkers.Manager.get_all_results()

    IO.puts("\n=== PROCESSAMENTO CONCLUÍDO ===")
    IO.puts("Resultados Finais: #{inspect(resultados)}")
  end
end
