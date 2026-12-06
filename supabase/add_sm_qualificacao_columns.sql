-- ==============================================================================
-- ADICIONAR / GARANTIR COLUNAS DO FORMULÁRIO DE QUALIFICAÇÃO EM 'public.crm_sm'
-- Operação exclusiva: Salário Maternidade (não altera 'public.crm')
-- Execute no SQL Editor do Supabase caso as colunas ainda não existam
-- ==============================================================================

ALTER TABLE IF EXISTS public.crm_sm
  ADD COLUMN IF NOT EXISTS contribuicao_inss TEXT DEFAULT '',
  ADD COLUMN IF NOT EXISTS segunda_atividade TEXT DEFAULT '',
  ADD COLUMN IF NOT EXISTS ja_pediu_beneficio TEXT DEFAULT '';
