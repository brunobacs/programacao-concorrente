# ManagerWorkers

## Execução
```bash
  # abrir compilador elixir
  iex -S mix

  #executar a main, o 1o parametro é o problema e 2 segundo parametro é o numero de workers
  ManagerWorkers.run(ManagerWorkers.SparseMatrix, 20)
```

## Matrizes

Os arquivos "matrix_*.txt" estão no formato: linha, coluna, valor.

Matriz A
[
  0 0 2
  0 1 0
  3 0 4
]

Matriz B
[
  1 0 0
  5 0 0
  0 0 6
]

Matriz C resultante
[
  0 0 12
  5 0 0
  3 0 24
]
