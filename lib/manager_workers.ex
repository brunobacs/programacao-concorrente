defmodule ManagerWorkers do
  def run(problem_module, num_workers \\ 3) do

    tasks = problem_module.initial_tasks()
    IO.puts("Iniciando o Manager com #{length(tasks)} tarefas na bolsa...")

    {:ok, _pid} = ManagerWorkers.Manager.start_link(tasks)


    IO.puts("Iniciando #{num_workers} Workers em paralelo...\n")
    workers = Enum.map(1..num_workers, fn id ->
      {:ok, pid} = ManagerWorkers.Worker.start_link(id, problem_module)
      pid
    end)

    Enum.each(workers, fn pid ->
      ref = Process.monitor(pid)
      receive do: ({:DOWN, ^ref, :process, ^pid, _} -> :ok)
    end)

    resultados = ManagerWorkers.Manager.get_all_results()
    IO.puts("\n=== PROCESSAMENTO CONCLUÍDO ===")
    IO.puts("Total de linhas calculadas: #{length(resultados)}\n")

    IO.puts("--- Matriz C (Resultado Esparso) ---")
    resultados
    |> Enum.sort_by(fn {row_index, _cols} -> row_index end)
    |> Enum.each(fn {row_index, columns} ->
      colunas_formatadas =
        columns
        |> Enum.map(fn {c, v} -> "Col #{c}: #{v}" end)
        |> Enum.join(" | ")

      IO.puts("Linha #{row_index} -> [ #{colunas_formatadas} ]")
    end)
    IO.puts("------------------------------------\n")

    GenServer.stop(ManagerWorkers.Manager)

  end
end
