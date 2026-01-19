/*
* Copyright (c) 2023 Hunan OpenValley Digital Industry Development Co., Ltd.
* Licensed under the Apache License, Version 2.0 (the "License");
* you may not use this file except in compliance with the License.
* You may obtain a copy of the License at
*
*     http://www.apache.org/licenses/LICENSE-2.0
*
* Unless required by applicable law or agreed to in writing, software
* distributed under the License is distributed on an "AS IS" BASIS,
* WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
* See the License for the specific language governing permissions and
* limitations under the License.
*/

/**
 * 全局事务追踪器
 * RDB允许多个事务并发,但SQLite的IMMEDIATE事务会互斥
 */
export class TransactionTracker {
  private static activeCount: number = 0;

  static increment(): void {
    TransactionTracker.activeCount++;
  }

  static decrement(): void {
    if (TransactionTracker.activeCount > 0) {
      TransactionTracker.activeCount--;
    }
  }

  static getCount(): number {
    return TransactionTracker.activeCount;
  }

  static reset(): void {
    TransactionTracker.activeCount = 0;
  }
}
