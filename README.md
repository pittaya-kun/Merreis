# Merréis

Skill **Merreis** — Pesquisa e compara ofertas de produtos físicos no Brasil.

## O que faz

Encontra a **melhor compra real** (não o menor preço anunciado) considerando:
- Preço final (produto + frete + taxas − descontos confirmados)
- Cupons, desconto Pix, cashback (com condições)
- Reputação do vendedor e risco da oferta
- Histórico de preço quando disponível
- Entrega recomendações verificáveis com links diretos

## Princípios

1. **Identidade do produto** — confirmar modelo, versão, capacidade, condição
2. **Comparabilidade** — só variantes equivalentes
3. **Preço efetivo** — custo total entregue, não preço de etiqueta
4. **Fonte primária** — página da loja/vendedor
5. **Fonte independente** — comparadores, reviews, comunidades pra validar
6. **Atualidade** — data/hora da consulta registrada
7. **Evidência** — links diretos pra cada recomendação
8. **Incerteza explícita** — separar confirmado, informado, inferido
9. **Sem falsa economia** — preço riscado, % desconto, urgência ≠ bom negócio
10. **Sem viés de marketplace** — identificar quem vende e quem entrega

## Modos de operação

| Modo | Descrição |
|------|-----------|
| `RESEARCH` | Exploratório, comparação; não exige prontidão pra comprar |
| `BUYING DECISION` | Usuário já escolheu categoria/produto; verificação mais profunda |
| `PRICE CHECK` | Valida link/modelo/preço do usuário; compara e avalia competitividade |
| `WATCH` | Prepara critérios p/ monitoramento futuro (só se houver mecanismo real de agendamento) |

## Fontes

**Lojas/marketplaces**: Amazon BR, Mercado Livre, Magazine Luiza, KaBuM!, Pichau, Terabyte, Fast Shop, Casas Bahia, Carrefour, Leroy Merlin, lojas oficiais

**Comparadores/histórico**: Zoom, Buscapé, Google Shopping, Keepa (Amazon), ShopSavvy (validar cobertura BR)

**Comunidades**: Pelando, Promobit, Reddit (evidência complementar)

## Uso

A skill é invocada automaticamente quando o usuário pede pesquisa de ofertas no Brasil. Exemplos:

```
"Encontre o melhor preço do iPhone 15 Pro 256GB no Brasil"
"Quero um monitor 27\" QHD IPS pra trabalho, até R$ 1.500"
"Achei esse notebook por metade do preço normal. Vale a pena? [link]"
"Compare o preço final entregue no CEP 01310-100"
```

## Arquitetura

Camadas independentes (integrar só quando configurada e testada):

- **A** Navegação/extração: Playwright MCP, Firecrawl, busca web
- **B** Dados produto/preço: ShopSavvy, Keepa, Logimu, Zoom/Buscapé
- **C** Fontes comunitárias: Pelando, Promobit, Reddit
- **D** Normalização: esquema comum produto/oferta/evidência
- **E** Comparação/relatório: regras de identidade, custo efetivo, risco

## Segurança

- Não compra, não faz checkout, não cadastra dados pessoais
- Não solicita CPF, senha, cartão, credenciais
- CEP só para cálculo de frete; não armazenado
- Respeita ToS, robots.txt, limites das fontes
- Não contorna CAPTCHA, login, paywall, proteções

## Critérios de qualidade

Pesquisa concluída quando:
- [ ] Produto identificado sem ambiguidade
- [ ] ≥3 fontes independentes consultadas (quando disponíveis)
- [ ] Oferta recomendada verificada em fonte direta
- [ ] Preço, modalidade, frete, vendedor registrados
- [ ] Cupons/cashback tratados com condições
- [ ] Links diretos incluídos
- [ ] Data/hora registrada
- [ ] Limitações declaradas
- [ ] Recomendação justificada

## Licença

MIT License — veja [LICENSE](LICENSE)