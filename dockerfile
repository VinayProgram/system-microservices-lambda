# # FROM public.ecr.aws/lambda/nodejs:22
# # COPY package*.json .
# # RUN npm install -g pnpm
# # RUN pnpm install
# # COPY ./dist/apps/auth ${LAMBDA_TASK_ROOT}
# # CMD [ "index.handler" ]

FROM public.ecr.aws/lambda/nodejs:22 AS builder
WORKDIR /usr/app

# Copy root config files
COPY package*.json ./
COPY nest-cli.json tsconfig.* webpack.config.js ./

# Copy only the 'auth' app folder
COPY apps/auth ./apps/auth

# If you use shared libs (optional)
# COPY libs ./libs

RUN npm install -g pnpm
RUN pnpm install

# Build only the 'auth' app
RUN pnpm nest build auth

# --- Lambda Runtime Stage ---
FROM public.ecr.aws/lambda/nodejs:22
WORKDIR ${LAMBDA_TASK_ROOT}

# Copy node_modules and built output
COPY --from=builder /usr/app/node_modules ./node_modules
COPY --from=builder /usr/app/dist/apps/auth ./

# Set handler (entry point)
CMD ["index.handler"]
