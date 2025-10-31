*** Variables ***
# Configurações Gerais
${API_URL}             http://localhost:3000/api/v1
${FRONTEND_URL}        http://localhost:3000
${ADMIN_EMAIL}         admin@cinema.com
${ADMIN_PASSWORD}      admin123

# Teatro
${THEATER_NAME}        Sala A
${THEATER_CAPACITY}    150
${THEATER_TYPE}        IMAX
${THEATER_NAME_UPDATE}    Sala Atualizada
${THEATER_CAP_UPDATE}     200
${THEATER_NAME_DUP}      Sala Existente

# Autenticação
${CARLOS_NAME}           Carlos Santos
${CARLOS_EMAIL}          carlos@teste.com
${CARLOS_PASSWORD}       senha789
${INVALID_PASSWORD}      senhaerrada
${INVALID_TOKEN}         invalid.token.example
${AUTH_ENDPOINT_SUFFIX}  /auth

# Filmes
${MOVIE_TITLE}           Filme Novo
${MOVIE_SYNOPSIS}        Resumo
${MOVIE_DIRECTOR}        Diretor
@{MOVIE_GENRES}          Action
${MOVIE_DURATION}        120
${MOVIE_CLASSIFICATION}  PG-13
${MOVIE_RELEASEDATE}     2024-01-01
${UPDATED_TITLE}         Título Modificado

# Sessões
${SESSION_DATETIME}     2025-12-25T20:00:00.000Z

# Reservas e Preços
## Assentos
${SEAT_ROW}             A
${SEAT_NUMBER}          1
${SEAT_TYPE_FULL}       full
${SEAT_TYPE_HALF}       half

## Preços
${PRICE_FULL}          25
${PRICE_HALF}          12.5
${NEW_PRICE_FULL}      30
${NEW_PRICE_HALF}      15
${TOTAL_PRICE}         37.5  # Preço total para um ingresso inteiro + meio

## Pagamento e Status
${PAYMENT_METHOD}       credit_card
${STATUS_CANCELLED}     cancelled