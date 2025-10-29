def comparar_arquivos(arquivo1, arquivo2, log_saida='comparacao.log'):
    try:
        with open(arquivo1, 'r', encoding='utf-8') as f1, open(arquivo2, 'r', encoding='utf-8') as f2:
            linhas1 = f1.readlines()
            linhas2 = f2.readlines()

        with open(log_saida, 'w', encoding='utf-8') as log:
            max_linhas = max(len(linhas1), len(linhas2))
            for i in range(max_linhas):
                linha1 = linhas1[i].strip() if i < len(linhas1) else "<sem linha>"
                linha2 = linhas2[i].strip() if i < len(linhas2) else "<sem linha>"

                if linha1 != linha2:
                    log.write(f"Diferença na linha {i+1}:\n")
                    log.write(f"  Arquivo 1: {linha1}\n")
                    log.write(f"  Arquivo 2: {linha2}\n")
                    log.write("-" * 40 + "\n")

        print(f"Comparação concluída. Diferenças salvas em '{log_saida}'.")

    except FileNotFoundError as e:
        print(f"Erro: {e}")
    except Exception as e:
        print(f"Ocorreu um erro inesperado: {e}")

# Exemplo de uso
comparar_arquivos('result.dat', 'result_reg_ref.dat')