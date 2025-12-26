#!/bin/bash
# MySQL 9.0 High Availability Recovery Script
# 컨테이너 장애 시 즉시 복구

set -e

echo "======================================"
echo "MySQL 9.0 Recovery Script"
echo "======================================"

# 컨테이너 존재 여부 확인 및 제거
if docker ps -a --format '{{.Names}}' | grep -q '^mysql90$'; then
    echo "기존 mysql90 컨테이너 제거 중..."
    docker rm -f mysql90 2>/dev/null || true
fi

# 컨테이너 재생성
echo "MySQL 9.0 컨테이너 복구 중..."
docker run -d \
  --name mysql90 \
  --entrypoint /entrypoint-wrapper/entrypoint-wrapper.sh \
  -p 3309:3306 \
  -v mysql90-data:/var/lib/mysql \
  -v mysql90-config:/etc/mysql \
  -v mysql90-logs:/var/log/mysql \
  -v mysql90-mycnf:/mycnf-source \
  -v mysql90-entrypoint:/entrypoint-wrapper \
  -e MYSQL_ROOT_PASSWORD=rootpassword \
  mysql:9.0 mysqld

echo ""
echo "MySQL 9.0 시작 대기 중 (약 15초)..."
sleep 15

# 상태 확인
if docker ps --format '{{.Names}}' | grep -q '^mysql90$'; then
    echo ""
    echo "✅ MySQL 9.0 복구 완료!"
    echo ""
    echo "접속 정보:"
    echo "  - 포트: 3309"
    echo "  - 사용자: root"
    echo "  - 비밀번호: rootpassword"
    echo ""
    echo "접속 방법:"
    echo "  docker exec -it mysql90 mysql -uroot -prootpassword"
    echo "  mysql -h 127.0.0.1 -P 3309 -uroot -prootpassword"
else
    echo ""
    echo "❌ MySQL 9.0 복구 실패!"
    echo "로그 확인: docker logs mysql90"
    exit 1
fi
