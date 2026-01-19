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
 * 按数据库实例追踪事务
 * 同一个数据库实例内的事务需要串行执行
 */
export class TransactionTracker {
  // 使用 Map 按数据库实例ID追踪事务计数
  private static dbTransactionMap: Map<number, number> = new Map();

  static increment(dbId: number): void {
    const count = TransactionTracker.dbTransactionMap.get(dbId) || 0;
    TransactionTracker.dbTransactionMap.set(dbId, count + 1);
  }

  static decrement(dbId: number): void {
    const count = TransactionTracker.dbTransactionMap.get(dbId) || 0;
    if (count > 0) {
      TransactionTracker.dbTransactionMap.set(dbId, count - 1);
    }
  }

  static getCount(dbId: number): number {
    return TransactionTracker.dbTransactionMap.get(dbId) || 0;
  }

  static reset(dbId?: number): void {
    if (dbId !== undefined) {
      TransactionTracker.dbTransactionMap.delete(dbId);
    } else {
      TransactionTracker.dbTransactionMap.clear();
    }
  }
}
