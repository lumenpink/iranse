# Iransé

**Iransé** (de *ìránṣẹ́*, iorubá: mensageiro, quem é enviado com uma incumbência e volta com a resposta)  — pronuncia-se **i-ran-XÉ** (o *ṣ* de *ìránṣẹ́* tem som de *x*, como em *xícara*, e a sílaba forte é a última)é o despachante de inferência local do ecossistema Tulipa: um intermediário entre os clientes internos e o gestor de modelos.

Clientes como o Lauda (e futuros clientes de voz e de código) não falam com o gestor de modelos diretamente. Falam com o Iransé, que recebe o pedido, enfileira, despacha e devolve a resposta.

## Por que ele existe

Hoje a inferência roda no obizero, um notebook antigo de hardware limitado, atrás do Ollama. O desenho assume hardware fraco e fila como condição normal, não como exceção:

- vários clientes disputando um único gestor de modelos;
- modelos que demoram a carregar e descarregam quando ociosos;
- trabalhos de fundo (embeddings, lote) que não têm pressa e pedidos interativos (conversa, voz) com gente esperando do outro lado.

Quando o hardware for substituído por algo mais potente, o Iransé continua sendo a fila: muda o teto do que dá pra rodar, não o desenho.

## Contrato

- **Nome estável, nunca endereço de máquina.** Os clientes alcançam o despachante por um nome DNS estável. O endereço atrás do nome muda quando o hardware mudar; nenhum cliente guarda endereço de máquina fixo.
- **O cliente declara o modelo.** Em cada pedido, principalmente em embeddings, o cliente diz qual modelo quer. O despachante entrega resultado daquele modelo ou devolve erro claro — nunca substitui por outro modelo em silêncio.
- **A resposta carrega a identidade do modelo.** Quem consome o resultado sabe qual modelo o gerou e registra isso junto (ex.: ao lado de um vetor indexado). Trocar o modelo de embedding é uma migração consciente, com reindexação, nunca uma troca transparente: vetores de modelos diferentes não são intercambiáveis.
- **O gestor atrás é um adaptador interno.** Hoje é o Ollama. Trocar o gestor (outro servidor de inferência amanhã) é trocar o adaptador interno do Iransé, sem mudar uma linha dos clientes.

## Fila e prioridades

- **Fila única.** Todo pedido passa pela mesma fila, arbitrada pelo despachante. É ele quem ordena, não cada cliente por conta própria.
- **Classes de prioridade.** Pedidos **interativos** (conversa com o Qwen, TTS/STT) atravessam a fila. Pedidos de **fundo** (embeddings, processamento em lote) esperam e retomam depois.
- **Preempção por cancelamento.** A API do Ollama não tem prioridade nem cancelamento. Quando um pedido interativo chega, o despachante aborta a conexão da execução de fundo em andamento — é assim que o gestor cancela o trabalho — e o item cancelado volta à fila como pendente, para ser retomado depois. Preempção só vale para trabalho de fundo descartável ou retomável.
- **Consumidor calmo.** Quem chama o despachante o trata como fila: espera a resposta, tenta de novo com backoff em caso de indisponibilidade e mantém o item pendente sem falha dura. Nada no ecossistema precisa de tempo real ainda.

## Não-objetivos da v1

- **Não é um servidor de inferência.** O Iransé não roda modelos; ele despacha pedidos para quem roda.
- **Não substitui o Baquara.** RAG e MCP são do Baquara (repo `baquara-rs`, parado). O Iransé é uma peça vizinha, só de despacho.
- **Sem interface web.** Serviço de infraestrutura, acessado por API pelos clientes internos.

## Decisões registradas

Registradas por Lumen em 2026-12-14:

- **Nome:** Iransé, mensageiro em iorubá, na linha de nomes iorubá/tupi da parte de IA do ecossistema.
- **Embedding solicitado pelo cliente:** o cliente declara o modelo; substituição silenciosa é proibida.
- **Acesso por nome DNS estável:** clientes nunca usam endereço de máquina.
- **Ollama como fila por desenho:** consumidores esperam, tentam de novo e mantêm pendentes; a fila com prioridade e preempção é política do despachante, não do gestor.

---

Desenvolvido com autonomia tecnológica travesti por [lumen.pink](https://lumen.pink).
