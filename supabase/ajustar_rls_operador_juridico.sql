-- ==============================================================================
-- Script de Ajuste de RLS (Permissões de Leitura e Edição) para Operador Jurídico
-- Aplica nas tabelas 'crm' (Aposentadoria) e 'crm_sm' (Salário Maternidade)
-- Execute este script no SQL Editor do Supabase (Dashboard -> SQL Editor -> Run)
-- ==============================================================================

-- 1. Garantir permissões básicas nas tabelas para usuários autenticados
DO $$
BEGIN
  IF to_regclass('public.crm') IS NOT NULL THEN
    GRANT SELECT, INSERT, UPDATE ON TABLE public.crm TO authenticated;

    -- Remove políticas antigas com o mesmo nome caso já existam
    DROP POLICY IF EXISTS "Equipe juridica e supervisores podem ver todos os cards crm" ON public.crm;
    DROP POLICY IF EXISTS "Equipe juridica e supervisores podem atualizar cards crm" ON public.crm;

    -- Permite leitura de todos os cards para admin, supervisores e operador_juridico (e insucessos para analista)
    CREATE POLICY "Equipe juridica e supervisores podem ver todos os cards crm"
    ON public.crm
    FOR SELECT
    TO authenticated
    USING (
      auth.uid() = user_id
      OR EXISTS (
        SELECT 1 FROM public.profiles p
        WHERE p.id = auth.uid()
          AND (
            p.role IN ('admin', 'supervisor_comercial', 'supervisor_juridico', 'operador_juridico', 'advogado')
            OR p.id = '91a1904c-8f54-4943-bc8c-0b97cbcdcd26'
          )
      )
      OR (
        status IN ('negado', 'planejamento', 'recuperacao', 'no_show', 'recusado', 'perdido', 'desqualificado', 'churn')
        AND EXISTS (
          SELECT 1 FROM public.profiles p
          WHERE p.id = auth.uid() AND p.role = 'analista'
        )
      )
    );

    -- Permite atualização dos cards pela equipe jurídica e supervisores
    CREATE POLICY "Equipe juridica e supervisores podem atualizar cards crm"
    ON public.crm
    FOR UPDATE
    TO authenticated
    USING (
      auth.uid() = user_id
      OR EXISTS (
        SELECT 1 FROM public.profiles p
        WHERE p.id = auth.uid()
          AND (
            p.role IN ('admin', 'supervisor_comercial', 'supervisor_juridico', 'operador_juridico', 'advogado')
            OR p.id = '91a1904c-8f54-4943-bc8c-0b97cbcdcd26'
          )
      )
    )
    WITH CHECK (
      auth.uid() = user_id
      OR EXISTS (
        SELECT 1 FROM public.profiles p
        WHERE p.id = auth.uid()
          AND (
            p.role IN ('admin', 'supervisor_comercial', 'supervisor_juridico', 'operador_juridico', 'advogado')
            OR p.id = '91a1904c-8f54-4943-bc8c-0b97cbcdcd26'
          )
      )
    );
  END IF;

  IF to_regclass('public.crm_sm') IS NOT NULL THEN
    GRANT SELECT, INSERT, UPDATE ON TABLE public.crm_sm TO authenticated;

    DROP POLICY IF EXISTS "Equipe juridica e supervisores podem ver todos os cards crm_sm" ON public.crm_sm;
    DROP POLICY IF EXISTS "Equipe juridica e supervisores podem atualizar cards crm_sm" ON public.crm_sm;

    CREATE POLICY "Equipe juridica e supervisores podem ver todos os cards crm_sm"
    ON public.crm_sm
    FOR SELECT
    TO authenticated
    USING (
      auth.uid() = user_id
      OR EXISTS (
        SELECT 1 FROM public.profiles p
        WHERE p.id = auth.uid()
          AND (
            p.role IN ('admin', 'supervisor_comercial', 'supervisor_juridico', 'operador_juridico', 'advogado')
            OR p.id = '91a1904c-8f54-4943-bc8c-0b97cbcdcd26'
          )
      )
      OR (
        status IN ('negado', 'planejamento', 'recuperacao', 'no_show', 'recusado', 'perdido', 'desqualificado', 'churn')
        AND EXISTS (
          SELECT 1 FROM public.profiles p
          WHERE p.id = auth.uid() AND p.role = 'analista'
        )
      )
    );

    CREATE POLICY "Equipe juridica e supervisores podem atualizar cards crm_sm"
    ON public.crm_sm
    FOR UPDATE
    TO authenticated
    USING (
      auth.uid() = user_id
      OR EXISTS (
        SELECT 1 FROM public.profiles p
        WHERE p.id = auth.uid()
          AND (
            p.role IN ('admin', 'supervisor_comercial', 'supervisor_juridico', 'operador_juridico', 'advogado')
            OR p.id = '91a1904c-8f54-4943-bc8c-0b97cbcdcd26'
          )
      )
    )
    WITH CHECK (
      auth.uid() = user_id
      OR EXISTS (
        SELECT 1 FROM public.profiles p
        WHERE p.id = auth.uid()
          AND (
            p.role IN ('admin', 'supervisor_comercial', 'supervisor_juridico', 'operador_juridico', 'advogado')
            OR p.id = '91a1904c-8f54-4943-bc8c-0b97cbcdcd26'
          )
      )
    );
  END IF;
END $$;

-- 2. Consulta de verificação: confira o cargo (role) e a operação (aposentadoria/maternidade) da Giovanna
SELECT id, full_name, email, role, operacao
FROM public.profiles
WHERE full_name ILIKE '%giovanna%' OR email ILIKE '%giovanna%';
