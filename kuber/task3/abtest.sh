#!/bin/bash

for _ in {1..100}; do
  curl -s http://abtest.local | grep -o "v[12]"
done