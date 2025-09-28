#!/bin/bash

# Spring Boot Docker Test Runner
# Usage: ./run-tests.sh [option]
# Options:
#   fast        - Run tests using Docker build (fastest)
#   compose     - Run tests using docker-compose
#   coverage    - Run tests with coverage report
#   watch       - Run tests in watch mode (development)
#   clean       - Clean up test containers and volumes

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[TEST RUNNER]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Default option
OPTION=${1:-fast}

case $OPTION in
    "fast")
        print_status "Running tests using Docker build (fastest method)..."
        docker build --target test -t spring-boot-demo-test .
        print_success "Tests completed successfully!"
        ;;

    "compose")
        print_status "Running tests using docker-compose..."
        docker-compose -f docker-compose.test.yml up --build test
        print_success "Tests completed successfully!"
        ;;

    "coverage")
        print_status "Running tests with coverage report..."
        docker-compose -f docker-compose.test.yml up --build test-with-coverage
        print_success "Tests with coverage completed! Check target/site/jacoco/index.html"
        ;;

    "watch")
        print_status "Running tests in watch mode..."
        print_warning "Press Ctrl+C to stop watching"
        docker-compose -f docker-compose.test.yml up --build test
        while true; do
            print_status "Watching for file changes... (Press Ctrl+C to exit)"
            sleep 5
            docker-compose -f docker-compose.test.yml up --build test
        done
        ;;

    "clean")
        print_status "Cleaning up test containers and volumes..."
        docker-compose -f docker-compose.test.yml down -v --remove-orphans
        docker rmi spring-boot-demo-test 2>/dev/null || true
        print_success "Cleanup completed!"
        ;;

    "help"|"-h"|"--help")
        echo "Spring Boot Docker Test Runner"
        echo ""
        echo "Usage: ./run-tests.sh [option]"
        echo ""
        echo "Options:"
        echo "  fast        Run tests using Docker build (fastest, default)"
        echo "  compose     Run tests using docker-compose"
        echo "  coverage    Run tests with coverage report"
        echo "  watch       Run tests in watch mode (development)"
        echo "  clean       Clean up test containers and volumes"
        echo "  help        Show this help message"
        echo ""
        echo "Examples:"
        echo "  ./run-tests.sh              # Run tests (fast mode)"
        echo "  ./run-tests.sh coverage     # Run with coverage"
        echo "  ./run-tests.sh clean        # Clean up"
        ;;

    *)
        print_error "Unknown option: $OPTION"
        print_status "Use './run-tests.sh help' to see available options"
        exit 1
        ;;
esac