defmodule ManagerWorkers.Worker do
  def start_link(id, problem_module) do
    # worker nao guarda estado interno
    # cria uma thread e assim q estiver ok, executa work
    Task.start_link(fn -> work(id, problem_module) end)
  end

  defp work(id, module) do
    case ManagerWorkers.Manager.get_task() do
      {:task, task} ->
        case module.process(task) do
          {:result, res}      -> ManagerWorkers.Manager.put_result(res)
          {:new_tasks, tasks} -> ManagerWorkers.Manager.add_tasks(tasks) # torna possivel injetar novas tarefas
          :ok                 -> ManagerWorkers.Manager.task_done()
        end
        work(id, module) # recursao pela cauda para pegar nova tarefa

      #wait e halt sao sinais enviados pelo gerente via genserver
      :wait ->
        :timer.sleep(50)
        work(id, module) # idem

      :halt ->
        IO.puts("Worker #{id} encerrando. Sem mais tarefas.")
        :ok
    end
  end
end
