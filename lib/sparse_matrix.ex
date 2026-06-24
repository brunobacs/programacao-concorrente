defmodule ManagerWorkers.SparseMatrix do
  @behaviour ManagerWorkers.Problem

  defp ler_matriz(arquivo, agrupar_por) do
    File.stream!(arquivo)
    |> Stream.map(&String.trim/1) # pra remover os espaços \n
    |> Stream.reject(&(&1 == ""))
    |> Enum.map(fn linha ->
      [l, c, v] = String.split(linha)
      {String.to_integer(l), String.to_integer(c), String.to_float(v)}
    end)

    |> Enum.group_by(
      fn {l, c, _v} -> if agrupar_por == :linha, do: l, else: c end,
      fn {l, c, v} -> if agrupar_por == :linha, do: {c, v}, else: {l, v} end
    )

    |> Enum.map(fn {idx, elementos} -> {idx, Enum.sort(elementos)} end)
  end

  @impl true
  def initial_tasks do
    ler_matriz("matriz_a.txt", :linha)
  end

  def matrix_b_columns do
    ler_matriz("matriz_b.txt", :coluna)
  end

  # prepara para o worker de fato mandar pro gerente
  @impl true
  def process({row_index, row_a_elements}) do
    b_cols = matrix_b_columns()

    row_c =
      Enum.map(b_cols, fn {col_index, col_b_elements} ->
        sum = inner_product(row_a_elements, col_b_elements, 0.0)
        {col_index, sum}
      end)
      |> Enum.reject(fn {_col_idx, sum} -> sum == 0.0 end)

    {:result, {row_index, row_c}}
  end

  #Produto interno de vetores esparsos
  defp inner_product([{c, val_a} | rest_a], [{r, val_b} | rest_b], sum) when c == r do
    inner_product(rest_a, rest_b, sum + (val_a * val_b))
  end

  defp inner_product([{c, _} | _] = a, [{r, _} | rest_b], sum) when c > r do
    inner_product(a, rest_b, sum)
  end

  defp inner_product([{c, _} | rest_a], [{r, _} | _] = b, sum) when c < r do
    inner_product(rest_a, b, sum)
  end

  defp inner_product(_, _, sum), do: sum
end
