defmodule ManagerWorkers.Manager do
  use GenServer

  # --- API Pública ---
  def start_link(initial_tasks) do
    GenServer.start_link(__MODULE__, initial_tasks, name: __MODULE__)
  end

  def get_task do
    GenServer.call(__MODULE__, :get_task)
  end

  def put_result(result) do
    GenServer.cast(__MODULE__, {:put_result, result})
  end

  def get_all_results do
    GenServer.call(__MODULE__, :get_all_results)
  end

  # --- Callbacks do GenServer ---
  @impl true
  def init(tasks) do
    # O estado inicial é uma tupla contendo a fila de tarefas e a lista de resultados
    {:ok, {tasks, []}}
  end

  @impl true
  def handle_call(:get_task, _from, {[], results}) do
    # Se a bolsa de tarefas estiver vazia, avisa o worker
    {:reply, :empty, {[], results}}
  end

  @impl true
  def handle_call(:get_task, _from, {[task | rest_tasks], results}) do
    # Remove a primeira tarefa da bolsa e a entrega ao worker
    {:reply, {:task, task}, {rest_tasks, results}}
  end

  @impl true
  def handle_cast({:put_result, result}, {tasks, results}) do
    # Adiciona o resultado recebido à lista de resultados
    {:noreply, {tasks, [result | results]}}
  end

  @impl true
  def handle_call(:get_all_results, _from, state = {_tasks, results}) do
    {:reply, results, state}
  end
end
