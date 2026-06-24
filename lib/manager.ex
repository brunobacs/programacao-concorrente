defmodule ManagerWorkers.Manager do
  use GenServer

  def start_link(tasks), do: GenServer.start_link(__MODULE__, tasks, name: __MODULE__)
  def get_task, do: GenServer.call(__MODULE__, :get_task)
  def put_result(res), do: GenServer.cast(__MODULE__, {:put_result, res})
  def add_tasks(tasks), do: GenServer.cast(__MODULE__, {:add_tasks, tasks})
  def task_done, do: GenServer.cast(__MODULE__, :task_done)
  def get_all_results, do: GenServer.call(__MODULE__, :get_all_results)

  @impl true
  def init(tasks), do: {:ok, %{tasks: tasks, results: [], active: 0}}

  #Casamento de padrões com múltiplas cláusulas para o produto interno eficiente de vetores esparsos

  @impl true
  def handle_call(:get_task, _from, state) do
    case state.tasks do
      [task | rest] ->
        {:reply, {:task, task}, %{state | tasks: rest, active: state.active + 1}}
      [] when state.active > 0 ->
        {:reply, :wait, state}
      [] ->
        {:reply, :halt, state}
    end
  end


  @impl true
  def handle_cast({:put_result, res}, state) do
    {:noreply, %{state | results: [res | state.results], active: state.active - 1}}
  end

  @impl true
  def handle_cast({:add_tasks, new_tasks}, state) do
    {:noreply, %{state | tasks: new_tasks ++ state.tasks, active: state.active - 1}}
  end

  @impl true
  def handle_cast(:task_done, state) do
    {:noreply, %{state | active: state.active - 1}}
  end

  @impl true
  def handle_call(:get_all_results, _from, state), do: {:reply, state.results, state}
end
