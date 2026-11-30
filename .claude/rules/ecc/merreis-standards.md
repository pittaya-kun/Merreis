# Merreis Standards — Regras Obrigatórias

## 1. Fonte Primária Sempre
- **Nunca** recomende produto/preço sem verificar na página da loja/vendedor
- Comparadores (Zoom, Buscapé), reviews e comunidades são **fontes complementares**, não primárias
- Cada recomendação deve ter link direto para a oferta verificada

## 2. Verificação Obrigatória
- Identidade: confirmar GTIN/MPN/part_number + variante (capacidade, cor, condição)
- Preço efetivo: produto + frete + taxas − cupons confirmados − cashback confirmado
- Reputação: vendedor identificado, rating, tempo de conta, política de devolução
- Disponibilidade: em estoque / limitado / pré-venda / esgotado (verificado na hora)

## 3. Schema Canônico Obrigatório
Todo dado passa pelo schema em `core/models.py`:
- `Product`, `Offer`, `Evidence`, `QualityScore`, `Baseline`, `ScoredProduct`
- Sem exceção — dados fora do schema não entram no pipeline

## 4. Atualidade
- Registrar `collected_at` (ISO 8601 UTC) em toda coleta
- Preço > 24h = "precisa revalidar"
- Baseline recalculado a cada nova coleta significativa (n≥30 amostras)

## 5. Incerteza Explícita
Separar sempre:
- ✅ **Confirmado**: verificado na fonte primária agora
- ℹ️ **Informado pela loja**: preço, estoque, frete como a loja mostra
- 🔍 **Inferido**: calculado/estimado pelo pipeline (ex: cashback estimado, baseline)

## 6. Sem Falsa Economia
- Preço riscado, % desconto, "últimas unidades", timer → **não contam como sinal de bom negócio**
- Decisão baseada em: eficiência marginal + reputação + garantia + prazo

## 7. Sem Viés de Marketplace
- Identificar sempre: **quem vende** (seller) e **quem entrega** (fulfillment)
- Amazon: vendido por Amazon vs. marketplace
- Mercado Livre: oficial vs. loja parceira vs. pessoa física
- Magazine Luiza: 1P vs. 3P (seller)

## 8. Evidência Rastreável
- Todo `Offer` tem `evidence_hash` (SHA256 do HTML snapshot)
- Logs em `.claude/logs/evidence_YYYYMMDD.jsonl`
- Snapshot HTML salvo se necessário para auditoria

## 9. Ponytail no Código
- Agente builder usa skill `ponytail` (full/ultra)
- Menor mudança que resolve o problema
- YAGNI: não implemente o que não foi pedido
- Código legível, testável, deletável

## 10. TDD Obrigatório no Core
- Testes em `core/tests/` antes de implementação
- Cobertura ≥80% no core/
- Hook `tdd-enforcer.sh` bloqueia Write/Edit sem teste correspondente

## 11. Brasil First
- Só domínios .br ou com operação oficial no Brasil
- Frete calculado para CEP brasileiro
- Preços em BRL, pagamento Pix/boleto/cartão BR
- Garantia e suporte no Brasil

## 12. Segurança
- **Nunca** solicitar CPF, senha, cartão, credenciais
- CEP só para frete, **não armazenar**
- Não executar arquivos baixados de lojas/anúncios
- Respeitar ToS, robots.txt, rate limits das fontes
- Não contornar CAPTCHA, login, paywall
